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

  /// Parses a scanned QR / text payload. Returns `null` for anything that is
  /// not a TasteMemory invite, so ordinary QR codes never open the join flow.
  static Invite? tryParse(String raw) {
    final Uri? uri = Uri.tryParse(raw.trim());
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
}
