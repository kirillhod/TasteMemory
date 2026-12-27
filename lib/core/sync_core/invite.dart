import 'dart:convert';

import '../models/models.dart';

/// QR / file invite of a family group: group id + open key (SPEC S6.2).
///
/// Payload: `tastememory://invite?v=1&group_id=<id>&name=<name>&key=<key>`.
/// In Phase 1 invites are generated and shown as QR; joining arrives in Phase 2.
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

  Uri toUri() => Uri(
    scheme: 'tastememory',
    host: 'invite',
    queryParameters: <String, String>{
      'v': '$version',
      'group_id': groupId,
      'name': groupName,
      'key': key,
    },
  );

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
    if (uri == null || uri.scheme != 'tastememory' || uri.host != 'invite') {
      return null;
    }
    final Map<String, String> q = uri.queryParameters;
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

  /// Parses an invite from pasted text: either the bare URI/JSON or a shared
  /// message that contains `tastemory://invite?...` anywhere in the text.
  static Invite? tryParseText(String raw) {
    final Invite? direct = tryParse(raw);
    if (direct != null) {
      return direct;
    }
    final RegExp pattern = RegExp(r'tastememory://invite\?[^\s<>]+');
    for (final Match match in pattern.allMatches(raw)) {
      String candidate = match.group(0)!;
      while (candidate.isNotEmpty &&
          ".,;:!?)»”\"'".contains(candidate[candidate.length - 1])) {
        candidate = candidate.substring(0, candidate.length - 1);
      }
      final Invite? invite = tryParse(candidate);
      if (invite != null) {
        return invite;
      }
    }
    return null;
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
