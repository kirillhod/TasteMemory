import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:bonsoir/bonsoir.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

import '../data/tastememory_repository.dart';
import '../models/models.dart';
import 'export_format.dart';
import 'photo_hash.dart';

/// mDNS/DNS-SD service type used for LAN sync discovery (SPEC §7: bonsoir).
const String kLanServiceType = '_tastememory._tcp';

/// Header carrying the open group invite key for LAN requests (soft auth).
const String kLanKeyHeader = 'x-tm-key';

/// Upper bounds for inbound LAN bodies: a holder of the group key must not be
/// able to exhaust the receiver's memory with an unbounded upload.
const int kLanMaxBundleBytes = 32 * 1024 * 1024;
const int kLanMaxPhotoBytes = 16 * 1024 * 1024;

/// A TasteMemory device found on the local network.
class LanPeer {
  const LanPeer({
    required this.authorId,
    required this.authorName,
    required this.host,
    required this.port,
  });

  final String authorId;
  final String authorName;
  final String host;
  final int port;

  Uri get baseUri => Uri(scheme: 'http', host: host, port: port);

  @override
  String toString() => 'LanPeer($authorName, $host:$port)';
}

/// Honest result of one LAN exchange with a peer.
class LanSyncResult {
  const LanSyncResult({
    required this.peer,
    required this.productsAdded,
    required this.productsUpdated,
    required this.verdictsAdded,
    required this.verdictsUpdated,
    required this.authorsAdded,
    required this.aliasesChanged,
    required this.groupMerged,
    required this.photosReceived,
  });

  final LanPeer peer;
  final int productsAdded;
  final int productsUpdated;
  final int verdictsAdded;
  final int verdictsUpdated;
  final int authorsAdded;
  final int aliasesChanged;
  final bool groupMerged;
  final int photosReceived;

  bool get hasChanges =>
      productsAdded +
          productsUpdated +
          verdictsAdded +
          verdictsUpdated +
          authorsAdded +
          aliasesChanged >
      0;
}

class LanSyncException implements Exception {
  const LanSyncException(this.message);

  final String message;

  @override
  String toString() => 'LanSyncException: $message';
}

/// The peer was discovered earlier but its phone is no longer reachable
/// (connection refused/timeout: app closed, stale mDNS record or changed port).
class LanSyncUnreachableException extends LanSyncException {
  const LanSyncUnreachableException(super.message);

  @override
  String toString() => 'LanSyncUnreachableException: $message';
}

/// Local HTTP endpoint of one device (shelf). Serves only the current author's
/// group bundle and content-addressed photos; requires the group key header.
///
/// Invariant 1/2: never serves personal rows or foreign verdicts; foreign
/// bundles that arrive over LAN are merged only through [TasteMemoryRepository.importBundle].
class LanSyncServer {
  LanSyncServer(
    this.repo, {
    this.maxBundleBytes = kLanMaxBundleBytes,
    this.maxPhotoBytes = kLanMaxPhotoBytes,
  });

  final TasteMemoryRepository repo;
  final int maxBundleBytes;
  final int maxPhotoBytes;
  HttpServer? _server;

  bool get isRunning => _server != null;
  int? get port => _server?.port;

  Future<void> start({InternetAddress? address, int port = 0}) async {
    if (_server != null) {
      return;
    }
    final HttpServer server = await shelf_io.serve(
      handle,
      address ?? InternetAddress.anyIPv4,
      port,
    );
    server.autoCompress = true;
    _server = server;
  }

  Future<void> stop() async {
    final HttpServer? server = _server;
    _server = null;
    if (server != null) {
      await server.close(force: true);
    }
  }

  /// Handles one LAN request (also callable directly from tests).
  Future<Response> handle(Request request) async {
    final GroupManifest? manifest = await repo.readManifest();
    if (manifest == null) {
      return Response.notFound('No group');
    }
    final String? key = request.headers[kLanKeyHeader];
    if (key == null || key != manifest.key) {
      return Response.forbidden('Bad group key');
    }

    final List<String> segments = request.url.pathSegments;
    final String method = request.method.toUpperCase();

    if (method == 'GET' && segments.length == 1 && segments.single == 'bundle') {
      try {
        final ExportBundle bundle = await repo.buildAuthorExportBundle();
        return Response.ok(
          encodeExportBundle(bundle),
          headers: const <String, String>{'content-type': 'application/json; charset=utf-8'},
        );
      } on Object catch (error) {
        return Response.internalServerError(body: error.toString());
      }
    }

    if (method == 'POST' && segments.length == 1 && segments.single == 'bundle') {
      return _receiveBundle(request, manifest);
    }

    if (segments.length == 2 && segments.first == 'photos') {
      final String hash = segments[1];
      if (!isPhotoHashHex(hash)) {
        return Response.badRequest(body: 'Bad photo hash');
      }
      if (method == 'GET') {
        final Uint8List? bytes = await repo.storedPhotoBytes(hash);
        if (bytes == null) {
          return Response.notFound('Photo not found');
        }
        return Response.ok(
          bytes,
          headers: const <String, String>{'content-type': 'application/octet-stream'},
        );
      }
      if (method == 'POST') {
        try {
          final Uint8List? bytes = await _readBytesLimited(request, maxPhotoBytes);
          if (bytes == null) {
            return Response(413, body: 'Photo too large');
          }
          if (photoHashHex(bytes) != hash) {
            return Response.badRequest(body: 'Photo hash mismatch');
          }
          await repo.storePhotoBytes(hash, bytes);
          return Response(201, body: 'stored');
        } on Object catch (error) {
          return Response.badRequest(body: error.toString());
        }
      }
    }

    return Response.notFound('Not found');
  }

  Future<Response> _receiveBundle(Request request, GroupManifest localManifest) async {
    final ExportBundle bundle;
    try {
      final Uint8List? raw = await _readBytesLimited(request, maxBundleBytes);
      if (raw == null) {
        return Response(413, body: 'Bundle too large');
      }
      bundle = decodeExportBundle(utf8.decode(raw));
    } on Object catch (error) {
      return Response.badRequest(body: error.toString());
    }
    final GroupManifest? incoming = bundle.manifest;
    if (bundle.exportKind != ExportKind.group ||
        incoming == null ||
        incoming.groupId != localManifest.groupId ||
        incoming.key != localManifest.key) {
      return Response(409, body: 'Different group');
    }
    try {
      final Map<String, Uint8List> photos = <String, Uint8List>{};
      for (final Product product in bundle.products) {
        final String? hash = product.photoHash;
        if (hash == null || hash.isEmpty || photos.containsKey(hash)) {
          continue;
        }
        final Uint8List? bytes = await repo.storedPhotoBytes(hash);
        if (bytes != null) {
          photos[hash] = bytes;
        }
      }
      final ImportResult result = await repo.importBundle(bundle, photos: photos);
      return Response.ok(
        jsonEncode(<String, Object>{
          'productsAdded': result.productsAdded,
          'productsUpdated': result.productsUpdated,
          'verdictsAdded': result.verdictsAdded,
          'verdictsUpdated': result.verdictsUpdated,
          'authorsAdded': result.authorsAdded,
        }),
        headers: const <String, String>{'content-type': 'application/json; charset=utf-8'},
      );
    } on Object catch (error) {
      return Response.internalServerError(body: error.toString());
    }
  }

  /// Reads the request body up to [maxBytes]; returns `null` when the body is
  /// (or declares to be) larger, without buffering the rest.
  Future<Uint8List?> _readBytesLimited(Request request, int maxBytes) async {
    final int? declared = request.contentLength;
    if (declared != null && declared > maxBytes) {
      return null;
    }
    final BytesBuilder builder = BytesBuilder(copy: false);
    await for (final List<int> chunk in request.read()) {
      if (builder.length + chunk.length > maxBytes) {
        return null;
      }
      builder.add(chunk);
    }
    return builder.takeBytes();
  }
}

class _HttpReply {
  const _HttpReply(this.body);

  final List<int> body;
}

/// Exchanges author bundles and photos with [peer] over LAN.
///
/// Pushes my author bundle first (so the peer learns about me, which is what
/// makes QR pairing complete), then pulls the peer's bundle. Both directions
/// use the same deterministic merge/import rules as file import; repeating an
/// exchange is idempotent.
Future<LanSyncResult> exchangeWithPeer({
  required TasteMemoryRepository repo,
  required LanPeer peer,
  Duration timeout = const Duration(seconds: 8),
}) async {
  final GroupManifest? localManifest = await repo.readManifest();
  if (localManifest == null) {
    throw StateError('No group yet');
  }
  final HttpClient client = HttpClient()..connectionTimeout = timeout;
  final Map<String, String> headers = <String, String>{
    kLanKeyHeader: localManifest.key,
  };

  Future<_HttpReply> request(String method, String path, {List<int>? body}) async {
    final Uri uri = peer.baseUri.replace(path: path);
    final HttpClientRequest req = await client.openUrl(method, uri).timeout(timeout);
    headers.forEach(req.headers.set);
    if (body != null) {
      req.headers.contentLength = body.length;
      req.add(body);
    }
    final HttpClientResponse resp = await req.close().timeout(timeout);
    final BytesBuilder builder = BytesBuilder(copy: false);
    await for (final List<int> chunk in resp.timeout(timeout)) {
      builder.add(chunk);
    }
    final List<int> bytes = builder.takeBytes();
    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw LanSyncException(
        '${peer.authorName}: HTTP ${resp.statusCode} ${_short(utf8.decode(bytes, allowMalformed: true))}',
      );
    }
    return _HttpReply(bytes);
  }

  try {
    // 1. Push my author bundle and its photos to the peer.
    final ExportBundle myBundle = await repo.buildAuthorExportBundle();
    final Map<String, Uint8List> myPhotos = repo.collectPhotoBytes(myBundle.products);
    for (final MapEntry<String, Uint8List> photo in myPhotos.entries) {
      // A stale row whose file no longer matches its hash would be rejected
      // by the peer (400) and abort the whole exchange: skip it instead.
      if (photoHashHex(photo.value) != photo.key) {
        continue;
      }
      await request('POST', '/photos/${photo.key}', body: photo.value);
    }
    await request('POST', '/bundle', body: utf8.encode(encodeExportBundle(myBundle)));

    // 2. Pull the peer's bundle, fetch and verify its photos.
    final _HttpReply reply = await request('GET', '/bundle');
    final ExportBundle peerBundle = decodeExportBundle(utf8.decode(reply.body));
    final GroupManifest? peerManifest = peerBundle.manifest;
    if (peerBundle.exportKind != ExportKind.group || peerManifest == null) {
      throw LanSyncException('${peer.authorName}: not a group bundle');
    }
    if (peerManifest.groupId != localManifest.groupId || peerManifest.key != localManifest.key) {
      throw LanSyncException('${peer.authorName}: different group');
    }

    final Map<String, Uint8List> receivedPhotos = <String, Uint8List>{};
    for (final Product product in peerBundle.products) {
      final String? hash = product.photoHash;
      if (hash == null || hash.isEmpty || receivedPhotos.containsKey(hash)) {
        continue;
      }
      // Already stored locally (verified by hash): nothing new to fetch, and
      // the exchange must not report it as a change on every sync.
      if (await repo.storedPhotoBytes(hash) != null) {
        continue;
      }
      final Uri uri = peer.baseUri.replace(path: '/photos/$hash');
      final HttpClientRequest req = await client.getUrl(uri).timeout(timeout);
      headers.forEach(req.headers.set);
      final HttpClientResponse resp = await req.close().timeout(timeout);
      final BytesBuilder builder = BytesBuilder(copy: false);
      await for (final List<int> chunk in resp.timeout(timeout)) {
        builder.add(chunk);
      }
      final List<int> bytes = builder.takeBytes();
      if (resp.statusCode == 404) {
        continue;
      }
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw LanSyncException('${peer.authorName}: photo HTTP ${resp.statusCode}');
      }
      final Uint8List photoBytes = Uint8List.fromList(bytes);
      if (photoHashHex(photoBytes) != hash) {
        throw LanSyncException('${peer.authorName}: photo hash mismatch');
      }
      receivedPhotos[hash] = photoBytes;
    }

    final ImportResult imported = await repo.importBundle(
      peerBundle,
      photos: receivedPhotos,
    );
    return LanSyncResult(
      peer: peer,
      productsAdded: imported.productsAdded,
      productsUpdated: imported.productsUpdated,
      verdictsAdded: imported.verdictsAdded,
      verdictsUpdated: imported.verdictsUpdated,
      authorsAdded: imported.authorsAdded,
      aliasesChanged: imported.aliasesChanged,
      groupMerged: imported.groupMerged,
      photosReceived: receivedPhotos.length,
    );
  } on SocketException catch (error) {
    throw LanSyncUnreachableException(
      '${peer.authorName}: ${error.message} (${error.osError?.message ?? 'connection failed'})',
    );
  } on TimeoutException catch (error) {
    throw LanSyncUnreachableException('${peer.authorName}: timeout (${error.message ?? ''})');
  } finally {
    client.close(force: true);
  }
}

String _short(String text) => text.length <= 120 ? text : '${text.substring(0, 120)}…';

/// Interface for the local LAN node (real implementation: [LanSyncNode];
/// widget tests override it with a fake).
abstract class LanSyncService {
  bool get isRunning;
  int get discoveryPort;
  List<LanPeer> get currentPeers;
  Stream<List<LanPeer>> get peers;
  Object? get discoveryError;
  Future<void> start();
  Future<void> refreshDiscovery();
  Future<void> stop();
  Future<void> dispose();
  Future<LanSyncResult> syncWith(LanPeer peer);
}

/// mDNS instance name of a LAN node for [authorId]. Background nodes pass a
/// distinct [suffix] (e.g. `-bg`) so they do not advertise the same name as the
/// foreground node of the same device on another port.
String lanNodeInstanceName(String authorId, {String suffix = ''}) {
  final String short = authorId.length >= 8 ? authorId.substring(0, 8) : authorId;
  return 'TasteMemory-$short$suffix';
}

/// Runs the local HTTP server, advertises this device via mDNS and discovers
/// other devices of the same group (bonsoir + shelf, SPEC §7).
class LanSyncNode implements LanSyncService {
  LanSyncNode({
    required this.repo,
    this.discoveryEnabled = true,
    this.instanceSuffix = '',
  });

  final TasteMemoryRepository repo;
  final bool discoveryEnabled;
  final String instanceSuffix;

  LanSyncServer? _server;
  BonsoirBroadcast? _broadcast;
  BonsoirDiscovery? _discovery;
  StreamSubscription<BonsoirDiscoveryEvent>? _discoverySub;
  final Map<String, LanPeer> _peersById = <String, LanPeer>{};
  final StreamController<List<LanPeer>> _peersController =
      StreamController<List<LanPeer>>.broadcast();
  Completer<void>? _startCompleter;
  @override
  Object? discoveryError;

  @override
  bool get isRunning => _server?.isRunning ?? false;
  int? get port => _server?.port;
  @override
  int get discoveryPort => port ?? 0;
  @override
  List<LanPeer> get currentPeers => List<LanPeer>.unmodifiable(_peersById.values);
  @override
  Stream<List<LanPeer>> get peers => _peersController.stream;

  @override
  Future<void> start() async {
    if (isRunning) {
      return;
    }
    final Completer<void>? inFlight = _startCompleter;
    if (inFlight != null) {
      return inFlight.future;
    }
    final Completer<void> completer = Completer<void>();
    _startCompleter = completer;
    try {
      final GroupManifest? manifest = await repo.readManifest();
      final AuthorProfile? me = await repo.myProfile();
      if (manifest == null || me == null) {
        throw StateError('No group/profile yet');
      }
      _peersById.clear();
      discoveryError = null;

      final LanSyncServer server = LanSyncServer(repo);
      await server.start();
      _server = server;

      if (discoveryEnabled) {
        await _startDiscovery(manifest, me, server.port!);
      }
      _emitPeers();
      if (!completer.isCompleted) {
        completer.complete();
      }
    } on Object catch (error, stackTrace) {
      if (!completer.isCompleted) {
        completer.completeError(error, stackTrace);
      }
      rethrow;
    } finally {
      _startCompleter = null;
    }
  }

  Future<void> _startDiscovery(GroupManifest manifest, AuthorProfile me, int port) async {
    try {
      final BonsoirService service = BonsoirService(
        name: lanNodeInstanceName(me.id, suffix: instanceSuffix),
        type: kLanServiceType,
        port: port,
        attributes: <String, String>{
          'group': manifest.groupId,
          'author': me.id,
          'name': me.name,
        },
      );
      final BonsoirBroadcast broadcast = BonsoirBroadcast(service: service);
      await broadcast.initialize();
      broadcast.eventStream?.listen((BonsoirBroadcastEvent event) {
        if (event is BonsoirBroadcastUnknownEvent) {
          discoveryError = 'broadcast: ${event.id}';
        }
      });
      await broadcast.start();
      _broadcast = broadcast;
    } on Object catch (error) {
      discoveryError = error;
    }

    try {
      final BonsoirDiscovery discovery = BonsoirDiscovery(type: kLanServiceType);
      await discovery.initialize();
      _discoverySub = discovery.eventStream?.listen((BonsoirDiscoveryEvent event) {
        _onDiscoveryEvent(event, manifest, me.id, discovery);
      });
      await discovery.start();
      _discovery = discovery;
    } on Object catch (error) {
      discoveryError ??= error;
    }
  }

  void _onDiscoveryEvent(
    BonsoirDiscoveryEvent event,
    GroupManifest manifest,
    String meId,
    BonsoirDiscovery discovery,
  ) {
    switch (event) {
      case BonsoirDiscoveryServiceFoundEvent(:final BonsoirService service):
        // The Found event usually has no TXT attributes yet. Resolve first so
        // host/port/attributes arrive via Resolved/Updated, then filter by group.
        if (service.type == kLanServiceType || service.type.endsWith('._tcp')) {
          unawaited(service.resolve(discovery.serviceResolver));
        }
      case BonsoirDiscoveryServiceResolvedEvent(:final BonsoirService service):
        _upsertPeer(service, manifest.groupId, meId);
      case BonsoirDiscoveryServiceUpdatedEvent(:final BonsoirService service):
        if (service.hostAddresses.isEmpty || service.port <= 0) {
          if (service.type == kLanServiceType || service.type.endsWith('._tcp')) {
            unawaited(service.resolve(discovery.serviceResolver));
          }
        } else {
          _upsertPeer(service, manifest.groupId, meId);
        }
      case BonsoirDiscoveryServiceLostEvent(:final BonsoirService service):
        final String? authorId = service.attributes['author'];
        if (authorId != null && _peersById.remove(authorId) != null) {
          _emitPeers();
        }
      case BonsoirDiscoveryServiceResolveFailedEvent():
      case BonsoirDiscoveryStartedEvent():
      case BonsoirDiscoveryStoppedEvent():
      case BonsoirDiscoveryUnknownEvent():
        break;
    }
  }

  bool _matches(BonsoirService service, String groupId, String meId) {
    final Map<String, String> attributes = service.attributes;
    return attributes['group'] == groupId &&
        attributes['author'] != null &&
        attributes['author'] != meId;
  }

  void _upsertPeer(BonsoirService service, String groupId, String meId) {
    if (!_matches(service, groupId, meId)) {
      return;
    }
    final List<String> hosts = service.hostAddresses;
    if (hosts.isEmpty || service.port <= 0) {
      return;
    }
    String host = hosts.first;
    for (final String candidate in hosts) {
      if (!candidate.contains(':') && candidate.contains('.')) {
        host = candidate;
        break;
      }
    }
    final String authorId = service.attributes['author']!;
    final LanPeer peer = LanPeer(
      authorId: authorId,
      authorName: service.attributes['name'] ?? service.name,
      host: host,
      port: service.port,
    );
    final LanPeer? previous = _peersById[authorId];
    if (previous == null ||
        previous.host != peer.host ||
        previous.port != peer.port ||
        previous.authorName != peer.authorName) {
      _peersById[authorId] = peer;
      _emitPeers();
    }
  }

  void _emitPeers() {
    if (!_peersController.isClosed) {
      _peersController.add(currentPeers);
    }
  }

  @override
  Future<LanSyncResult> syncWith(LanPeer peer) =>
      exchangeWithPeer(repo: repo, peer: peer);

  Future<void> _stopDiscoveryOnly() async {
    await _discoverySub?.cancel();
    _discoverySub = null;
    final BonsoirDiscovery? discovery = _discovery;
    _discovery = null;
    if (discovery != null) {
      try {
        await discovery.stop();
      } on Object {
        // Discovery already stopped/unavailable.
      }
    }
    final BonsoirBroadcast? broadcast = _broadcast;
    _broadcast = null;
    if (broadcast != null) {
      try {
        await broadcast.stop();
      } on Object {
        // Broadcast already stopped/unavailable.
      }
    }
  }

  /// Restarts ONLY mDNS discovery/broadcast, keeping the same HTTP server and
  /// port so peers never see a stale port (avoids Connection refused).
  @override
  Future<void> refreshDiscovery() async {
    if (!isRunning) {
      await start();
      return;
    }
    final GroupManifest? manifest = await repo.readManifest();
    final AuthorProfile? me = await repo.myProfile();
    if (manifest == null || me == null) {
      return;
    }
    await _stopDiscoveryOnly();
    _peersById.clear();
    discoveryError = null;
    _emitPeers();
    if (discoveryEnabled) {
      await _startDiscovery(manifest, me, port!);
    }
    _emitPeers();
  }

  @override
  Future<void> stop() async {
    await _stopDiscoveryOnly();
    final LanSyncServer? server = _server;
    _server = null;
    if (server != null) {
      await server.stop();
    }
    _peersById.clear();
    _emitPeers();
  }

  @override
  Future<void> dispose() async {
    await stop();
    await _peersController.close();
  }
}
