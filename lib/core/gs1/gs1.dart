/// Minimal GS1 element-string parsing for DataMatrix codes (SPEC §2, §7).
///
/// Russia's "Честный ЗНАК" DataMatrix payloads are GS1 element strings that
/// start with AI 01 (GTIN, fixed 14 digits), followed by AI 21 (serial) and
/// other AIs separated by FNC1 (ASCII GS, 0x1D). TasteMemory only needs the GTIN:
/// serials and other AIs are dropped, so different packs of the same product
/// resolve to one product card (test case 5).
library;

import '../gtin/gtin.dart';

const String _gs = '\u001D';

/// Extracts the normalized GTIN-14 from [raw] if it carries a valid AI 01.
///
/// Returns `null` when the payload has no AI 01 or its GTIN fails the GS1
/// check digit. Serial numbers (AI 21) and other AIs are ignored.
String? parseGs1Gtin(String raw) {
  String? candidate;

  // ML Kit may keep a leading FNC1 or add one at the start of the payload.
  final String trimmed = raw.replaceFirst(RegExp('^[\\u001D\\u001E]+'), '');
  if (trimmed.startsWith('01') && trimmed.length >= 16) {
    final String digits = trimmed.substring(2, 16);
    if (_digits14.hasMatch(digits)) {
      candidate = digits;
    }
  }

  // AI 01 may also follow another element separator inside the payload.
  candidate ??= RegExp('(?:^|$_gs)01(\\d{14})').firstMatch(raw)?.group(1);
  if (candidate == null) {
    return null;
  }
  // AI 01 is always a 14-digit GTIN; reject it if the check digit is broken.
  return validateGtin(candidate) == null ? candidate : null;
}

/// Whether [raw] looks like a GS1 element string (starts with AI or carries FNC1).
bool looksLikeGs1(String raw) =>
    raw.startsWith('01') || raw.contains(_gs);

final RegExp _digits14 = RegExp(r'^[0-9]{14}$');
