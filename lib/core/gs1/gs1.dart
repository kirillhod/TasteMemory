/// Minimal GS1 parsing for 2D codes: element strings (DataMatrix / QR) and
/// GS1 Digital Link QR payloads (SPEC §2, §7).
///
/// GS1 marking payloads are element strings that start with AI 01 (GTIN, fixed
/// 14 digits), followed by AI 21 (serial) and other AIs separated by FNC1
/// (ASCII GS, 0x1D). TasteMemory only needs the GTIN: serials and other AIs are
/// dropped, so different packs of the same product resolve to one product card
/// (test case 5).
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

/// Extracts a normalized GTIN-14 from a GS1 Digital Link URI.
///
/// Digital Link QR codes on packages are ordinary URLs on any domain that carry
/// the primary identification AI 01 either as a path pair
/// (`https://example.com/01/04605825007430/10/BATCH`) or as a query parameter
/// (`https://example.com/...?01=04605825007430`). Other AIs are ignored.
///
/// Returns `null` when [raw] is not an http(s) URI with a valid AI 01 GTIN
/// (GTIN-8/12/13/14 with a correct check digit).
String? parseGs1DigitalLinkGtin(String raw) {
  final String trimmed = raw.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  final Uri? uri = Uri.tryParse(trimmed);
  if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
    return null;
  }
  String? candidate;
  final List<String> segments = uri.pathSegments;
  for (var i = 0; i + 1 < segments.length; i++) {
    if (segments[i] == '01') {
      candidate = segments[i + 1];
      break;
    }
  }
  candidate ??= uri.queryParameters['01'];
  if (candidate == null ||
      !_digitsOnly.hasMatch(candidate) ||
      !supportedGtinLengths.contains(candidate.length) ||
      validateGtin(candidate) != null) {
    return null;
  }
  return normalizeToGtin14(candidate);
}

final RegExp _digits14 = RegExp(r'^[0-9]{14}$');
final RegExp _digitsOnly = RegExp(r'^[0-9]+$');
