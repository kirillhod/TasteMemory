import 'package:mobile_scanner/mobile_scanner.dart';

import '../gs1/gs1.dart';
import '../gtin/gtin.dart';
import '../sync_core/invite.dart';

/// Result of turning a raw barcode / manual entry into something TasteMemory can
/// act on: a product key, a group invite, or an honest "not a product code".
sealed class ResolvedCode {
  const ResolvedCode();
}

sealed class ProductCode extends ResolvedCode {
  const ProductCode();

  /// What the catalog is looked up by: GTIN-14 or a weight-code alias.
  String get lookupKey;
}

/// Regular product code normalized to GTIN-14 (EAN-13/8, UPC-A/E, GS1 AI 01).
final class GtinProductCode extends ProductCode {
  const GtinProductCode(this.gtin14, {required this.sourceFormat});

  final String gtin14;
  final BarcodeFormat? sourceFormat;

  @override
  String get lookupKey => gtin14;
}

/// Weighted goods code: EAN-13 with prefix 2 (or GTIN-14 starting with 2).
///
/// Such codes are store/scale specific; they resolve to a product only through
/// an explicit binding (D5, SPEC §2).
final class WeightProductCode extends ProductCode {
  const WeightProductCode(this.code, {required this.sourceFormat});

  final String code;
  final BarcodeFormat? sourceFormat;

  @override
  String get lookupKey => code;
}

/// QR payload of a TasteMemory family invite. Never opens a product card.
final class InviteQrCode extends ResolvedCode {
  const InviteQrCode(this.invite);

  final Invite invite;
}

enum UnknownReason { notDigits, badCheckDigit, unsupportedPayload }

/// Code we cannot use as a product key (URL QR, random DataMatrix, broken code).
final class UnknownCode extends ResolvedCode {
  const UnknownCode(this.rawValue, this.reason);

  final String rawValue;
  final UnknownReason reason;
}

/// Resolves a scanned value.
///
/// [format] is the format reported by ML Kit; `null` means manual entry (the
/// value is then expected to be a validated GTIN-14 from the manual dialog).
ResolvedCode resolveBarcode({
  required String rawValue,
  required BarcodeFormat? format,
}) {
  final String raw = rawValue.trim();
  if (raw.isEmpty) {
    return UnknownCode(rawValue, UnknownReason.unsupportedPayload);
  }

  if (format == null) {
    return _resolveOrUnknown(raw, rawValue, sourceFormat: null);
  }

  switch (format) {
    case BarcodeFormat.ean13:
    case BarcodeFormat.ean8:
    case BarcodeFormat.upcA:
      return _resolveOrUnknown(raw, rawValue, sourceFormat: format);

    case BarcodeFormat.upcE:
      final String? upcA = expandUpcEToUpcA(raw);
      if (upcA == null) {
        return UnknownCode(rawValue, UnknownReason.notDigits);
      }
      final ProductCode? resolved = _resolveDigits(upcA, sourceFormat: format);
      if (resolved == null) {
        return UnknownCode(rawValue, UnknownReason.badCheckDigit);
      }
      return resolved;

    case BarcodeFormat.dataMatrix:
      final ProductCode? gs1 = _resolveGs1(raw, format);
      if (gs1 != null) {
        return gs1;
      }
      // Some packs carry a plain GTIN in a DataMatrix without GS1 AIs.
      if (_digitsOnly.hasMatch(raw)) {
        final ProductCode? plain = _resolveDigits(raw, sourceFormat: format);
        if (plain != null) {
          return plain;
        }
      }
      return UnknownCode(rawValue, UnknownReason.unsupportedPayload);

    case BarcodeFormat.qrCode:
      final Invite? invite = Invite.tryParse(raw);
      if (invite != null) {
        return InviteQrCode(invite);
      }
      final ProductCode? gs1 = _resolveGs1(raw, format);
      if (gs1 != null) {
        return gs1;
      }
      if (_digitsOnly.hasMatch(raw)) {
        final ProductCode? plain = _resolveDigits(raw, sourceFormat: format);
        if (plain != null) {
          return plain;
        }
      }
      return UnknownCode(rawValue, UnknownReason.unsupportedPayload);

    default:
      return UnknownCode(rawValue, UnknownReason.unsupportedPayload);
  }
}

ResolvedCode _resolveOrUnknown(
  String raw,
  String rawValue, {
  required BarcodeFormat? sourceFormat,
}) {
  final ProductCode? resolved = _resolveDigits(raw, sourceFormat: sourceFormat);
  if (resolved != null) {
    return resolved;
  }
  final bool wellFormed =
      _digitsOnly.hasMatch(raw) && supportedGtinLengths.contains(raw.length);
  return UnknownCode(
    rawValue,
    wellFormed ? UnknownReason.badCheckDigit : UnknownReason.notDigits,
  );
}

/// GS1 payloads in 2D codes: element strings (AI 01 + FNC1) and Digital Link
/// URIs, both reduced to their GTIN. Returns `null` when neither carries one.
ProductCode? _resolveGs1(String raw, BarcodeFormat format) {
  final String? gtin14 =
      parseGs1Gtin(raw) ?? parseGs1DigitalLinkGtin(raw);
  if (gtin14 == null) {
    return null;
  }
  return _productFromGtin14(gtin14, format);
}

/// Resolves 8/12/13/14 decimal digits. Returns `null` when the check digit
/// (or length) is invalid.
ProductCode? _resolveDigits(String raw, {required BarcodeFormat? sourceFormat}) {
  if (!_digitsOnly.hasMatch(raw) || !supportedGtinLengths.contains(raw.length)) {
    return null;
  }
  if (validateGtin(raw) != null) {
    return null;
  }
  if (raw.length == 13 && raw.startsWith('2')) {
    // EAN-13 variable-measure (weighted) code: keep it as an alias key.
    return WeightProductCode(raw, sourceFormat: sourceFormat);
  }
  return _productFromGtin14(normalizeToGtin14(raw), sourceFormat);
}

ProductCode _productFromGtin14(String gtin14, BarcodeFormat? format) {
  if (gtin14.startsWith('2')) {
    return WeightProductCode(gtin14, sourceFormat: format);
  }
  return GtinProductCode(gtin14, sourceFormat: format);
}

/// Expands an 8-digit UPC-E code into a 12-digit UPC-A code (GS1 rules).
///
/// Returns `null` when [upcE] is not 8 digits or uses a number system other
/// than 0/1. The check digit is carried over; callers validate the result.
String? expandUpcEToUpcA(String upcE) {
  if (!RegExp(r'^[0-9]{8}$').hasMatch(upcE)) {
    return null;
  }
  final String ns = upcE[0];
  if (ns != '0' && ns != '1') {
    return null;
  }
  final String d = upcE.substring(1, 7); // d1..d6
  final String check = upcE[7];
  final String last = d[5];
  final String body;
  if (last == '0' || last == '1' || last == '2') {
    body = '$ns${d[0]}${d[1]}$last' '0000' '${d[2]}${d[3]}${d[4]}';
  } else if (last == '3') {
    body = '$ns${d[0]}${d[1]}${d[2]}' '00000' '${d[3]}${d[4]}';
  } else if (last == '4') {
    body = '$ns${d[0]}${d[1]}${d[2]}${d[3]}' '00000' '${d[4]}';
  } else {
    body = '$ns${d[0]}${d[1]}${d[2]}${d[3]}${d[4]}' '0000' '$last';
  }
  return '$body$check';
}

final RegExp _digitsOnly = RegExp(r'^[0-9]+$');
