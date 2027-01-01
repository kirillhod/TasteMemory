import 'dart:convert';

import '../models/models.dart';

/// Base URL of the public GitHub Pages invite landing page (ADR-081).
/// The invite payload lives in the URL fragment so the group key is never sent
/// to the static host.
const String kInviteWebBase = 'https://kirillhod.github.io/TasteMemory/';

/// Host/path parts verified by the Android App Links intent filter.
const String kInviteWebHost = 'kirillhod.github.io';
const String kInviteWebPath = '/TasteMemory/';

/// QR / file / HTTPS-link invite of a family group: group id + open key
/// (SPEC S6.2, Q11, ADR-081).
///
/// Canonical shared link: `https://kirillhod.github.io/TasteMemory/#v=1&group_id=<id>&name=<name>&key=<key>`
/// (opens the app through Android App Links or the landing page button).
/// Legacy payload: `tastememory://invite?v=1&group_id=<id>&name=<name>&key=<key>`
/// — still parsed for compatibility with older QR codes and messages.
class Invite {
  const Invite({
    required this.groupId,
    required this.groupName,
    required this.key,
    this.version = 1,
  });

  factory Invite.fromManifest(GroupManifest manifest) => Invite(
    groupId: manifest.groupId,
    groupName: manifest.name,
    key: manifest.key,
  );

  final String groupId;
  final String groupName;
  final String key;
  final int version;

  Map<String, String> _queryParameters() => <String, String>{
    'v': '$version',
    'group_id': groupId,
    'name': groupName,
    'key': key,
  };

  /// Legacy custom-scheme URI (`tastememory://invite?...`).
  Uri toUri() => Uri(
    scheme: 'tastememory',
    host: 'invite',
    queryParameters: _queryParameters(),
  );

  /// Clickable HTTPS invite link shared in messengers and encoded in QR codes.
  Uri toWebUri() {
    final String query = Uri(queryParameters: _queryParameters()).query;
    return Uri.parse('$kInviteWebBase#$query');
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'format': 'tastememory.invite',
    'schema_version': kSchemaVersion,
    'version': version,
    'group_id': groupId,
    'name': groupName,
    'key': key,
  };

  /// Parses a scanned QR / text payload, an invite file JSON or an invite URI.
  /// Returns `null` for anything that is not a TasteMemory invite, so ordinary
  /// QR codes and foreign files never open the join flow.
  static Invite? tryParse(String raw) {
    final String trimmed = raw.trim();
    if (trimmed.startsWith('{')) {
      return _tryParseJson(trimmed);
    }
    final Uri? uri = Uri.tryParse(trimmed);
    if (uri == null) {
      return null;
    }
    if (uri.scheme == 'tastememory' && uri.host == 'invite') {
      return _fromQuery(uri.queryParameters);
    }
    final bool isWebInvite =
        uri.scheme == 'https' &&
        uri.host == kInviteWebHost &&
        (uri.path == '/TasteMemory' || uri.path.startsWith(kInviteWebPath));
    if (!isWebInvite) {
      return null;
    }
    try {
      // The payload is in the fragment to keep the group key out of server logs;
      // the query string is accepted too for manually edited links.
      final Map<String, String> params = uri.fragment.isNotEmpty
          ? Uri.splitQueryString(uri.fragment)
          : uri.queryParameters;
      return _fromQuery(params);
    } on FormatException {
      return null;
    }
  }

  /// Parses an invite from pasted text: either the bare URI/JSON or a shared
  /// message that contains an HTTPS invite link or the legacy custom-scheme link.
  static Invite? tryParseText(String raw) {
    final Invite? direct = tryParse(raw);
    if (direct != null) {
      return direct;
    }
    final RegExp pattern = RegExp(
      r'tastememory://invite\?[^\s<>]+'
      r'|https://kirillhod\.github\.io/TasteMemory/[^\s<>]+',
    );
    for (final Match match in pattern.allMatches(raw)) {
      String candidate = match.group(0)!;
      while (candidate.isNotEmpty &&
          ".,;:!?)]»”\"'".contains(candidate[candidate.length - 1])) {
        candidate = candidate.substring(0, candidate.length - 1);
      }
      final Invite? invite = tryParse(candidate);
      if (invite != null) {
        return invite;
      }
    }
    return null;
  }

  static Invite? _fromQuery(Map<String, String> q) {
    final String? groupId = q['group_id'];
    final String? key = q['key'];
    if (groupId == null || groupId.isEmpty || key == null || key.isEmpty) {
      return null;
    }
    return Invite(
      groupId: groupId,
      groupName: (q['name'] == null || q['name']!.isEmpty) ? 'Группа' : q['name']!,
      key: key,
      version: int.tryParse(q['v'] ?? '1') ?? 1,
    );
  }

  static Invite? _tryParseJson(String raw) {
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on Object {
      return null;
    }
    if (decoded is! Map<String, dynamic>) {
      return null;
    }
    final Object? format = decoded['format'];
    if (format != null && format != 'tastememory.invite') {
      return null;
    }
    final Object? groupId = decoded['group_id'];
    final Object? key = decoded['key'];
    if (groupId is! String || groupId.isEmpty || key is! String || key.isEmpty) {
      return null;
    }
    final Object? name = decoded['name'];
    final Object? version = decoded['version'];
    return Invite(
      groupId: groupId,
      groupName: name is String && name.isNotEmpty ? name : 'Группа',
      key: key,
      version: version is int ? version : int.tryParse('$version') ?? 1,
    );
  }
}
