/// GTIN validation and normalization.
///
/// SPEC §2: the product key is a normalized GTIN-14. The spike only needs
/// validation for manual code entry (S2: "ручной ввод валидирует контрольную
/// цифру"); GS1/DataMatrix parsing and weighted-code binding arrive in Phase 1.
library;

/// Why a string is not a valid GTIN.
enum GtinError {
  /// Input is empty or contains non-digit characters.
  notDigits,

  /// Length is not one of 8 (EAN-8), 12 (UPC-A / GTIN-12), 13 (EAN-13) or 14.
  unsupportedLength,

  /// The GS1 check digit does not match the data digits.
  badCheckDigit,
}

/// Lengths accepted as GS1 GTIN keys (GTIN-8, GTIN-12, GTIN-13, GTIN-14).
const Set<int> supportedGtinLengths = <int>{8, 12, 13, 14};

/// Validates [input] as GTIN-8, UPC-A, EAN-13 or GTIN-14.
///
/// Returns `null` when the input is valid, otherwise the first problem found.
GtinError? validateGtin(String input) {
  if (input.isEmpty || !_digitsOnly.hasMatch(input)) {
    return GtinError.notDigits;
  }
  if (!supportedGtinLengths.contains(input.length)) {
    return GtinError.unsupportedLength;
  }
  if (!_hasValidCheckDigit(input)) {
    return GtinError.badCheckDigit;
  }
  return null;
}

/// Whether [input] is a syntactically valid GTIN with a correct check digit.
bool isValidGtin(String input) => validateGtin(input) == null;

/// Left-pads a valid GTIN-8/12/13/14 to the 14-digit product key.
///
/// Throws [ArgumentError] if [input] is not a valid GTIN.
String normalizeToGtin14(String input) {
  final GtinError? error = validateGtin(input);
  if (error != null) {
    throw ArgumentError.value(input, 'input', 'Not a valid GTIN: $error');
  }
  return input.padLeft(14, '0');
}

final RegExp _digitsOnly = RegExp(r'^[0-9]+$');

/// GS1 mod-10 check: from the rightmost data digit, weights alternate 3, 1, 3, …
/// This rule is identical for GTIN-8, GTIN-12, GTIN-13 and GTIN-14.
bool _hasValidCheckDigit(String digits) {
  final int dataLength = digits.length - 1;
  var sum = 0;
  for (var i = 0; i < dataLength; i++) {
    final int digit = digits.codeUnitAt(dataLength - 1 - i) - 0x30;
    sum += i.isEven ? digit * 3 : digit;
  }
  final int expected = (10 - (sum % 10)) % 10;
  final int actual = digits.codeUnitAt(dataLength) - 0x30;
  return expected == actual;
}
