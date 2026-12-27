import 'file_stamp.dart';

/// File-name guard for "Open with" imports (ADR-045, ADR-053).
///
/// Only TasteMemory export/invite names are accepted; the structure matches the
/// writers: `tastememory-group-<name>-YYYYMMDD-HHMM.json`,
/// `tastememory-group-<name>-YYYYMMDD-HHMM-with-photos.zip` (the legacy
/// `tastememory-group-YYYYMMDD-HHMM...` without a name stays accepted),
/// `tastememory-personal-backup-YYYYMMDD-HHMM.json`,
/// `tastememory-personal-backup-YYYYMMDD-HHMM-with-photos.zip` and
/// `tastememory-invite-YYYYMMDD-HHMM.json` (a browser copy suffix like ` (1)`
/// before the extension is allowed). Keep in sync with `MainActivity.kt`'s
/// `EXPORT_FILE_NAME_REGEX`.
final RegExp _kExportFileName = RegExp(
  r'^tastememory-(?:group-(?:[A-Za-z0-9\u0400-\u04FF_-]{1,32}-)?\d{8}-\d{4}-with-photos(?: \(\d+\))?\.zip|group-(?:[A-Za-z0-9\u0400-\u04FF_-]{1,32}-)?\d{8}-\d{4}(?: \(\d+\))?\.json|personal-backup-\d{8}-\d{4}-with-photos(?: \(\d+\))?\.zip|personal-backup-\d{8}-\d{4}(?: \(\d+\))?\.json)$',
  caseSensitive: false,
);

/// Filesystem-safe group name slug used in group export file names.
///
/// Keeps Latin/Cyrillic letters, digits, `-` and `_`; other characters become
/// single `-` separators; limited to 32 characters; falls back to `group`.
String exportGroupSlug(String name) {
  final StringBuffer buffer = StringBuffer();
  bool lastDash = false;
  for (final int rune in name.trim().runes) {
    final String ch = String.fromCharCode(rune);
    final bool allowed = RegExp(r'[A-Za-z0-9\u0400-\u04FF_]').hasMatch(ch);
    if (allowed) {
      buffer.write(ch);
      lastDash = false;
    } else if (!lastDash && buffer.isNotEmpty) {
      buffer.write('-');
      lastDash = true;
    }
  }
  String slug = buffer.toString().replaceAll(RegExp(r'-+$'), '');
  if (slug.length > 32) {
    slug = slug.substring(0, 32).replaceAll(RegExp(r'-+$'), '');
  }
  return slug.isEmpty ? 'group' : slug;
}

/// File name for a group export: `tastememory-group-<slug>-<stamp>.json` or
/// `...-with-photos.zip`.
String groupExportFileName({
  required String groupName,
  required DateTime now,
  bool withPhotos = false,
}) {
  final String stamp = fileStamp(now);
  final String slug = exportGroupSlug(groupName);
  return withPhotos
      ? 'tastememory-group-$slug-$stamp-with-photos.zip'
      : 'tastememory-group-$slug-$stamp.json';
}

final RegExp _kInviteFileName = RegExp(
  r'^tastememory-invite-\d{8}-\d{4}(?: \(\d+\))?\.json$',
  caseSensitive: false,
);

bool isTasteMemoryExportFileName(String? name) {
  final String trimmed = name?.trim() ?? '';
  return trimmed.isNotEmpty && _kExportFileName.hasMatch(trimmed);
}

bool isTasteMemoryInviteFileName(String? name) {
  final String trimmed = name?.trim() ?? '';
  return trimmed.isNotEmpty && _kInviteFileName.hasMatch(trimmed);
}
