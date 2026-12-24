import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/gtin/gtin.dart';

void main() {
  group('validateGtin', () {
    test('accepts real-world valid codes of every supported length', () {
      // EAN-13 (Coca-Cola), EAN-8, UPC-A (GTIN-12), GTIN-14 with indicator 1.
      expect(validateGtin('5449000000996'), isNull);
      expect(validateGtin('96385074'), isNull);
      expect(validateGtin('036000291452'), isNull);
      expect(validateGtin('15449000000993'), isNull);
    });

    test('rejects a wrong check digit', () {
      expect(validateGtin('5449000000995'), GtinError.badCheckDigit);
      expect(validateGtin('96385075'), GtinError.badCheckDigit);
      expect(validateGtin('036000291453'), GtinError.badCheckDigit);
      expect(validateGtin('15449000000994'), GtinError.badCheckDigit);
    });

    test('rejects unsupported lengths', () {
      expect(validateGtin('1'), GtinError.unsupportedLength);
      expect(validateGtin('1234567'), GtinError.unsupportedLength);
      expect(validateGtin('123456789'), GtinError.unsupportedLength);
      expect(validateGtin('12345678901'), GtinError.unsupportedLength);
      expect(validateGtin('123456789012345'), GtinError.unsupportedLength);
    });

    test('rejects empty and non-digit input', () {
      expect(validateGtin(''), GtinError.notDigits);
      expect(validateGtin('54490000009a6'), GtinError.notDigits);
      expect(validateGtin(' 5449000000996'), GtinError.notDigits);
      expect(validateGtin('5449000000996 '), GtinError.notDigits);
      expect(validateGtin('-5449000000996'), GtinError.notDigits);
    });
  });

  group('normalizeToGtin14', () {
    test('left-pads valid codes to the 14-digit product key', () {
      expect(normalizeToGtin14('5449000000996'), '05449000000996');
      expect(normalizeToGtin14('96385074'), '00000096385074');
      expect(normalizeToGtin14('036000291452'), '00036000291452');
      expect(normalizeToGtin14('15449000000993'), '15449000000993');
    });

    test('throws ArgumentError for invalid input', () {
      expect(() => normalizeToGtin14('5449000000995'), throwsArgumentError);
      expect(() => normalizeToGtin14('123'), throwsArgumentError);
      expect(() => normalizeToGtin14('abc'), throwsArgumentError);
    });
  });

  test('isValidGtin mirrors validateGtin', () {
    expect(isValidGtin('5449000000996'), isTrue);
    expect(isValidGtin('5449000000995'), isFalse);
  });
}
