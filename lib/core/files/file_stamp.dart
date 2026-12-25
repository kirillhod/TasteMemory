String _two(int value) => value.toString().padLeft(2, '0');

/// Compact timestamp used in export file names: `YYYYMMDD-HHMM`.
String fileStamp(DateTime now) =>
    '${now.year}${_two(now.month)}${_two(now.day)}-${_two(now.hour)}${_two(now.minute)}';
