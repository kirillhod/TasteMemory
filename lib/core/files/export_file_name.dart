/// File-name guard for "Open with" imports (ADR-045, ADR-053).
///
/// Only TasteMemory export/invite names are accepted; the structure matches the
/// writers: `tastememory-group-YYYYMMDD-HHMM.json`,
/// `tastememory-group-YYYYMMDD-HHMM-with-photos.zip`,
/// `tastememory-personal-backup-YYYYMMDD-HHMM.json`,
/// `tastememory-personal-backup-YYYYMMDD-HHMM-with-photos.zip` and
/// `tastememory-invite-YYYYMMDD-HHMM.json` (a browser copy suffix like ` (1)`
/// before the extension is allowed). Keep in sync with `MainActivity.kt`'s
/// `EXPORT_FILE_NAME_REGEX`.
final RegExp _kExportFileName = RegExp(
  r'^tastememory-(?:group-\d{8}-\d{4}-with-photos(?: \(\d+\))?\.zip|group-\d{8}-\d{4}(?: \(\d+\))?\.json|personal-backup-\d{8}-\d{4}-with-photos(?: \(\d+\))?\.zip|personal-backup-\d{8}-\d{4}(?: \(\d+\))?\.json)$',
  caseSensitive: false,
);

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
