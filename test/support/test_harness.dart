import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/data/tastememory_repository.dart';
import 'package:tastememory/core/files/device_identity.dart';
import 'package:tastememory/core/files/external_link.dart';
import 'package:tastememory/core/files/gallery_image_picker.dart';
import 'package:tastememory/core/files/invite_link.dart';
import 'package:tastememory/core/files/opened_file.dart';
import 'package:tastememory/core/files/share_gateway.dart';
import 'package:tastememory/core/db/app_database.dart';
import 'package:tastememory/core/files/file_transfer.dart';
import 'package:tastememory/core/files/photo_picker.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/off/off_client.dart';
import 'package:tastememory/core/providers.dart';
import 'package:tastememory/core/reminders/reminder_gateway.dart';
import 'package:tastememory/core/sync_core/hotspot.dart';
import 'package:tastememory/core/sync_core/lan_sync.dart';
import 'package:tastememory/core/theme/app_theme.dart';
import 'package:tastememory/core/ui/route_observer.dart';
import 'package:tastememory/features/scanner/application/scanner_providers.dart';
import 'package:tastememory/features/scanner/domain/scan_code.dart';
import 'package:tastememory/l10n/generated/app_localizations.dart';

class FakeReminderGateway implements ReminderGateway {
  bool enabled = true;
  bool permissionResult = true;
  int requestCalls = 0;
  int scheduleCalls = 0;
  int cancelCalls = 0;
  int? lastStartMinutes;
  int? lastEndMinutes;
  String? lastTitle;
  String? lastBody;
  String? lastChannelName;
  String? lastChannelDescription;

  @override
  Future<bool> notificationsEnabled() async => enabled;

  @override
  Future<bool> requestPermission() async {
    requestCalls++;
    enabled = permissionResult;
    return permissionResult;
  }

  @override
  Future<void> scheduleDailyReminder({
    required int startMinutes,
    required int endMinutes,
    required String title,
    required String body,
    required String channelName,
    required String channelDescription,
  }) async {
    scheduleCalls++;
    lastStartMinutes = startMinutes;
    lastEndMinutes = endMinutes;
    lastTitle = title;
    lastBody = body;
    lastChannelName = channelName;
    lastChannelDescription = channelDescription;
  }

  @override
  Future<void> cancelReminders() async {
    cancelCalls++;
  }
}

class FakeFileTransfer implements FileTransfer {
  String? exportResult = 'saved.json';
  String? lastExportedName;
  String? lastExportedContent;
  Uint8List? lastExportedBytes;
  String? lastExportedMime;
  final List<String> exportedNames = <String>[];

  String? nextImportContent;
  Uint8List? nextImportBytes;
  String? nextImportName;
  Object? nextImportError;

  @override
  Future<String?> exportText({required String fileName, required String content}) async {
    lastExportedName = fileName;
    lastExportedContent = content;
    exportedNames.add(fileName);
    return exportResult;
  }

  @override
  Future<String?> exportBytes({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    lastExportedName = fileName;
    lastExportedBytes = bytes;
    lastExportedMime = mimeType;
    exportedNames.add(fileName);
    return exportResult;
  }

  @override
  Future<PickedFile?> pickExportFile() async {
    final Object? error = nextImportError;
    if (error != null) {
      nextImportError = null;
      throw error;
    }
    final Uint8List? bytes = nextImportBytes;
    if (bytes != null) {
      nextImportBytes = null;
      return PickedFile(name: nextImportName ?? 'import.zip', bytes: bytes);
    }
    final String? content = nextImportContent;
    if (content == null) {
      return null;
    }
    nextImportContent = null;
    return PickedFile(
      name: nextImportName ?? 'import.json',
      bytes: Uint8List.fromList(utf8.encode(content)),
    );
  }
}

class FakeDeviceIdentityGateway implements DeviceIdentityGateway {
  String? androidIdValue;
  int calls = 0;

  @override
  Future<String?> androidId() async {
    calls++;
    return androidIdValue;
  }
}

class FakeOffClient implements OffClient {
  OffProduct? result;
  int calls = 0;
  String? lastGtin;

  @override
  String get languageCode => 'en';

  @override
  Future<OffProduct?> fetchByGtin(String gtin14) async {
    calls++;
    lastGtin = gtin14;
    return result;
  }
}

class FakePhotoPicker implements PhotoPicker {
  String? nextPath;
  String? nextAvatar;
  PhotoSource? lastSource;
  PhotoSource? lastAvatarSource;
  int calls = 0;
  int avatarCalls = 0;

  @override
  Future<String?> pickAndCompress({PhotoSource source = PhotoSource.gallery}) async {
    calls++;
    lastSource = source;
    return nextPath;
  }

  @override
  Future<String?> pickAvatar({PhotoSource source = PhotoSource.gallery}) async {
    avatarCalls++;
    lastAvatarSource = source;
    return nextAvatar;
  }
}

class FakeOpenedFileGateway implements OpenedFileGateway {
  OpenedFilePayload? pending;
  void Function()? _handler;
  int takeCalls = 0;

  void enqueue(OpenedFilePayload payload, {bool notify = false}) {
    pending = payload;
    if (notify) {
      _handler?.call();
    }
  }

  void notifyAvailable() => _handler?.call();

  @override
  Future<OpenedFilePayload> takeOpenedFile() async {
    takeCalls++;
    final OpenedFilePayload? payload = pending;
    pending = null;
    return payload ?? const OpenedFilePayload(status: OpenedFileStatus.none);
  }

  @override
  void setAvailableHandler(void Function()? handler) {
    _handler = handler;
  }
}

class FakeShareGateway implements ShareGateway {
  String? lastText;
  String? lastSubject;
  int calls = 0;
  int fileCalls = 0;
  String? lastFileName;
  Uint8List? lastFileBytes;
  String? lastFileMime;
  String? lastFileSubject;
  Object? nextError;

  @override
  Future<void> shareText({required String text, String? subject}) async {
    calls++;
    lastText = text;
    lastSubject = subject;
    final Object? error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
  }

  @override
  Future<void> shareFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? subject,
  }) async {
    fileCalls++;
    lastFileName = fileName;
    lastFileBytes = bytes;
    lastFileMime = mimeType;
    lastFileSubject = subject;
    final Object? error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
  }
}

class FakeExternalLinkGateway implements ExternalLinkGateway {
  final List<String> openedUrls = <String>[];
  Object? nextError;

  @override
  Future<void> openUrl(String url) async {
    openedUrls.add(url);
    final Object? error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
  }
}

class FakeGalleryImagePicker implements GalleryImagePicker {
  String? nextPath;
  int calls = 0;
  Object? nextError;

  @override
  Future<String?> pickFromGallery() async {
    calls++;
    final Object? error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
    final String? path = nextPath;
    nextPath = null;
    return path;
  }
}

class FakeImageCodeDecoder implements ImageCodeDecoder {
  List<ScannedCode> nextCodes = const <ScannedCode>[];
  String? lastPath;
  int calls = 0;
  Object? nextError;

  @override
  Future<List<ScannedCode>> decodeImage(String path) async {
    calls++;
    lastPath = path;
    final Object? error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
    return nextCodes;
  }
}

class FakeInviteLinkGateway implements InviteLinkGateway {
  String? pending;
  void Function()? _handler;
  int takeCalls = 0;

  void enqueue(String raw, {bool notify = false}) {
    pending = raw;
    if (notify) {
      _handler?.call();
    }
  }

  @override
  Future<String?> takeInviteLink() async {
    takeCalls++;
    final String? raw = pending;
    pending = null;
    return raw;
  }

  @override
  void setAvailableHandler(void Function()? handler) {
    _handler = handler;
  }
}

class FakeLanSyncService implements LanSyncService {
  bool _running = false;
  int startCalls = 0;
  int stopCalls = 0;
  @override
  Object? discoveryError;
  List<LanPeer> peersList = <LanPeer>[];
  final StreamController<List<LanPeer>> _peers = StreamController<List<LanPeer>>.broadcast();
  LanSyncResult Function(LanPeer peer)? onSync;
  Object? nextSyncError;

  @override
  bool get isRunning => _running;

  @override
  int get discoveryPort => 44444;

  @override
  List<LanPeer> get currentPeers => List<LanPeer>.unmodifiable(peersList);

  @override
  Stream<List<LanPeer>> get peers => _peers.stream;

  void emitPeers() {
    if (!_peers.isClosed) {
      _peers.add(currentPeers);
    }
  }

  @override
  Future<void> start() async {
    _running = true;
    startCalls++;
    emitPeers();
  }

  int refreshCalls = 0;

  @override
  Future<void> refreshDiscovery() async {
    refreshCalls++;
    emitPeers();
  }

  @override
  Future<void> stop() async {
    _running = false;
    stopCalls++;
  }

  @override
  Future<void> dispose() async {
    await stop();
  }

  @override
  Future<LanSyncResult> syncWith(LanPeer peer) async {
    final Object? error = nextSyncError;
    if (error != null) {
      nextSyncError = null;
      throw error;
    }
    final LanSyncResult Function(LanPeer)? handler = onSync;
    if (handler != null) {
      return handler(peer);
    }
    return LanSyncResult(
      peer: peer,
      productsAdded: 0,
      productsUpdated: 0,
      verdictsAdded: 0,
      verdictsUpdated: 0,
      authorsAdded: 0,
      aliasesChanged: 0,
      groupMerged: false,
      photosReceived: 0,
    );
  }
}

class FakeHotspotService implements HotspotService {
  HotspotInfo nextInfo = const HotspotInfo(ssid: 'TasteMemory-test', password: '12345678');
  Object? nextError;
  int startCalls = 0;
  int stopCalls = 0;

  @override
  Future<HotspotInfo> start() async {
    startCalls++;
    final Object? error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
    return nextInfo;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
  }
}

class FakeReminderTimePicker {
  int calls = 0;
  int? lastInitialMinutes;
  TimeOfDay? nextTime;

  Future<TimeOfDay?> pick(BuildContext context, {required int initialMinutes}) async {
    calls++;
    lastInitialMinutes = initialMinutes;
    return nextTime;
  }
}

/// Shared widget-test harness: an in-memory database, a real repository with a
/// controllable clock, and fakes for every platform service.
class TestHarness {
  TestHarness({DateTime Function()? clock})
    : clock = clock ?? (() => DateTime.now().toUtc()) {
    db = AppDatabase.memory();
    repo = TasteMemoryRepository(
      db,
      clock: () => this.clock(),
      docsDirectory: _docsDirectory,
      deviceIdentity: deviceIdentity,
    );
  }

  late final AppDatabase db;
  late final TasteMemoryRepository repo;
  DateTime Function() clock;
  Directory? _docsDir;

  Future<Directory> _docsDirectory() async =>
      _docsDir ??= Directory.systemTemp.createTempSync('tastememory_test_docs_');
  FakeDeviceIdentityGateway deviceIdentity = FakeDeviceIdentityGateway();
  FakeReminderGateway reminders = FakeReminderGateway();
  FakeFileTransfer files = FakeFileTransfer();
  FakeOffClient off = FakeOffClient();
  FakePhotoPicker photos = FakePhotoPicker();
  FakeOpenedFileGateway openedFiles = FakeOpenedFileGateway();
  FakeShareGateway share = FakeShareGateway();
  FakeExternalLinkGateway externalLinks = FakeExternalLinkGateway();
  FakeInviteLinkGateway inviteLinks = FakeInviteLinkGateway();
  FakeGalleryImagePicker gallery = FakeGalleryImagePicker();
  FakeImageCodeDecoder imageDecoder = FakeImageCodeDecoder();
  FakeReminderTimePicker timePicker = FakeReminderTimePicker();
  FakeLanSyncService lan = FakeLanSyncService();
  FakeHotspotService hotspot = FakeHotspotService();

  Future<void> onboard({String name = 'Me', String emoji = '🙂', bool withFamily = false}) =>
      repo.completeOnboarding(name: name, emoji: emoji, withFamily: withFamily);

  Future<String> myId() async => (await repo.myProfile())!.id;

  void setClock(DateTime value) {
    clock = () => value;
  }

  /// Best-effort cleanup: widget trees may still hold drift stream listeners
  /// when tearDowns run, so closing is fire-and-forget (the in-memory database
  /// dies with the test process anyway).
  void close() {
    unawaited(db.close().catchError((Object _) {}));
    final Directory? dir = _docsDir;
    if (dir != null) {
      try {
        dir.deleteSync(recursive: true);
      } on Object {
        // Best-effort temp cleanup.
      }
    }
  }
}

/// Call once per test file that uses [TestHarness].
void setUpTestHarness() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
}

List<Override> harnessOverrides(
  TestHarness h, {
  List<Override> overrides = const <Override>[],
}) {
  return <Override>[
    databaseProvider.overrideWithValue(h.db),
    repositoryProvider.overrideWithValue(h.repo),
    reminderGatewayProvider.overrideWithValue(h.reminders),
    fileTransferProvider.overrideWithValue(h.files),
    offClientProvider.overrideWithValue(h.off),
    photoPickerProvider.overrideWithValue(h.photos),
    openedFileGatewayProvider.overrideWithValue(h.openedFiles),
    shareGatewayProvider.overrideWithValue(h.share),
    externalLinkGatewayProvider.overrideWithValue(h.externalLinks),
    inviteLinkGatewayProvider.overrideWithValue(h.inviteLinks),
    galleryImagePickerProvider.overrideWithValue(h.gallery),
    imageCodeDecoderProvider.overrideWithValue(h.imageDecoder),
    lanSyncProvider.overrideWithValue(h.lan),
    hotspotProvider.overrideWithValue(h.hotspot),
    ...overrides,
  ];
}

Widget wrapApp(
  TestHarness h,
  Widget home, {
  List<Override> overrides = const <Override>[],
  bool reactiveTheme = false,
  ThemeMode themeMode = ThemeMode.light,
  bool? alwaysUse24HourFormat,
  Locale locale = const Locale('en'),
}) {
  Widget mediaBuilder(BuildContext context, Widget? child) {
    if (alwaysUse24HourFormat == null) {
      return child!;
    }
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: alwaysUse24HourFormat),
      child: child!,
    );
  }

  final List<Override> allOverrides = harnessOverrides(h, overrides: overrides);
  if (!reactiveTheme) {
    return ProviderScope(
      overrides: allOverrides,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: themeMode,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        navigatorObservers: <NavigatorObserver>[appRouteObserver],
        builder: mediaBuilder,
        home: home,
      ),
    );
  }
  return ProviderScope(
    overrides: allOverrides,
    child: Consumer(
      builder: (BuildContext context, WidgetRef ref, Widget? _) {
        final AppAccent accent = ref.watch(appAccentProvider);
        final ThemeMode themeMode = ref.watch(appThemeModeProvider);
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(accent: accent),
          darkTheme: AppTheme.dark(accent: accent),
          themeMode: themeMode,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          navigatorObservers: <NavigatorObserver>[appRouteObserver],
          builder: mediaBuilder,
          home: home,
        );
      },
    ),
  );
}

/// Lets pending SnackBar timers finish so tests never end with live timers.
Future<void> drainSnackBars(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

/// A tall phone-like viewport so lazily built ListView children stay reachable
/// in widget tests without manual scrolling.
void useTallViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Unmounts the widget tree and flushes drift's zero-duration stream-close
/// timers, so flutter_test's pending-timer invariant stays happy.
Future<void> unmountApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 50));
}

/// Reads a drift stream `.first` in real async. Inside `testWidgets` fake
/// async, drift's stream queries wait for a timer that only advances on
/// `pump`, so a bare `await watch...().first` would never complete.
Future<List<Verdict>> repoVerdicts(WidgetTester tester, TestHarness h) async {
  final List<Verdict>? rows = await tester.runAsync(() => h.repo.watchVerdicts().first);
  return rows!;
}

Future<List<TryEntry>> repoTryItems(WidgetTester tester, TestHarness h) async {
  final List<TryEntry>? rows = await tester.runAsync(() => h.repo.watchTryItems().first);
  return rows!;
}

Future<List<Product>> repoProducts(WidgetTester tester, TestHarness h) async {
  final List<Product>? rows = await tester.runAsync(() => h.repo.watchProducts().first);
  return rows!;
}

/// Pumps frames until drift streams have delivered their first snapshots.
Future<void> settleDatabase(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
  await tester.pumpAndSettle();
}

/// Convenience for tests that need a ready profile with a known id.
Future<void> seedPersonalVerdict(
  TestHarness h, {
  required String gtin,
  required String name,
  required VerdictValue value,
  String? note,
  int? stars,
  String? photoPath,
}) async {
  final Product product = await h.repo.quickAddProduct(gtin14: gtin, name: name, photoPath: photoPath);
  await h.repo.putVerdict(
    productRef: product.ref,
    space: Space.personal,
    value: value,
    stars: stars,
    note: note,
  );
}

/// Adds a stale family author's group verdict via import (author id 'mom').
Future<void> seedFamilyOpinion(
  TestHarness h, {
  required String productRef,
  required String productName,
  String authorId = 'mom',
  String authorName = 'Мама',
  String emoji = '👩',
  VerdictValue value = VerdictValue.buy,
  int? stars,
  String? note,
  Duration receivedAgo = Duration.zero,
  bool left = false,
}) async {
  GroupManifest manifest = await h.repo.readManifest() ?? await h.repo.createGroup(name: 'Семья');
  final DateTime receivedAt = DateTime.now().toUtc().subtract(receivedAgo);
  final DateTime savedClock = h.clock();
  final Product product = await h.repo.productByRef(productRef) ?? await h.repo.quickAddProduct(gtin14: productRef, name: productName);
  final ExportBundle bundle = ExportBundle(
    exportedAt: receivedAt,
    exportKind: ExportKind.group,
    manifest: manifest.copyWith(
      members: <GroupMember>[
        ...manifest.members,
        GroupMember(
          id: authorId,
          name: authorName,
          emoji: emoji,
          role: MemberRole.editor,
          joinedAt: receivedAt,
          leftAt: left ? receivedAt : null,
        ),
      ],
    ),
    authors: <AuthorProfile>[
      for (final GroupMember m in manifest.members) AuthorProfile(id: m.id, name: m.name, emoji: m.emoji),
      AuthorProfile(id: authorId, name: authorName, emoji: emoji),
    ],
    products: <Product>[product],
    verdicts: <Verdict>[
      Verdict(
        authorId: authorId,
        productRef: product.ref,
        space: Space.group,
        value: value,
        stars: stars,
        note: note,
        updatedAt: receivedAt,
        version: 1,
      ),
    ],
  );
  h.clock = () => receivedAt;
  try {
    await h.repo.importBundle(bundle);
  } finally {
    h.clock = () => savedClock;
  }
}
