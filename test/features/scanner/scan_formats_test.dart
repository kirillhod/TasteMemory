import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tastememory/features/scanner/domain/scan_code.dart';
import 'package:tastememory/features/scanner/domain/scan_formats.dart';

void main() {
  group('fixed format set (SPEC §2 / S2)', () {
    test('contains exactly EAN-13/8, UPC-A/E, DataMatrix and QR', () {
      expect(kScanFormats, <BarcodeFormat>[
        BarcodeFormat.ean13,
        BarcodeFormat.ean8,
        BarcodeFormat.upcA,
        BarcodeFormat.upcE,
        BarcodeFormat.dataMatrix,
        BarcodeFormat.qrCode,
      ]);
    });

    test('does not include any other format', () {
      for (final BarcodeFormat format in BarcodeFormat.values) {
        final bool expected = const <BarcodeFormat>{
          BarcodeFormat.ean13,
          BarcodeFormat.ean8,
          BarcodeFormat.upcA,
          BarcodeFormat.upcE,
          BarcodeFormat.dataMatrix,
          BarcodeFormat.qrCode,
        }.contains(format);
        expect(isSupportedScanFormat(format), expected, reason: '$format');
      }
    });

    test('provides short labels', () {
      expect(scanFormatLabel(BarcodeFormat.ean13), 'EAN-13');
      expect(scanFormatLabel(BarcodeFormat.ean8), 'EAN-8');
      expect(scanFormatLabel(BarcodeFormat.upcA), 'UPC-A');
      expect(scanFormatLabel(BarcodeFormat.upcE), 'UPC-E');
      expect(scanFormatLabel(BarcodeFormat.dataMatrix), 'DataMatrix');
      expect(scanFormatLabel(BarcodeFormat.qrCode), 'QR');
    });
  });

  group('pickScannedCode', () {
    final DateTime at = DateTime(2026, 12, 24, 12);

    test('returns the first supported barcode with a payload', () {
      final ScannedCode? code = pickScannedCode(
        const <Barcode>[
          Barcode(format: BarcodeFormat.code128, rawValue: 'ignored'),
          Barcode(format: BarcodeFormat.ean13),
          Barcode(format: BarcodeFormat.ean13, rawValue: ''),
          Barcode(format: BarcodeFormat.ean13, rawValue: '4607034110019'),
          Barcode(format: BarcodeFormat.qrCode, rawValue: 'second'),
        ],
        at,
      );

      expect(code, isNotNull);
      expect(code!.value, '4607034110019');
      expect(code.format, BarcodeFormat.ean13);
      expect(code.capturedAt, at);
      expect(code.isManual, isFalse);
    });

    test('keeps DataMatrix payloads untouched for the GS1 layer', () {
      const String gs1 = '010460703411001921abc';
      final ScannedCode? code = pickScannedCode(
        const <Barcode>[
          Barcode(format: BarcodeFormat.dataMatrix, rawValue: gs1),
        ],
        at,
      );
      expect(code!.value, gs1);
      expect(code.format, BarcodeFormat.dataMatrix);
    });

    test('passes QR payloads through (group invites are routed later)', () {
      final ScannedCode? code = pickScannedCode(
        const <Barcode>[
          Barcode(format: BarcodeFormat.qrCode, rawValue: 'tastememory://invite?x=1'),
        ],
        at,
      );
      expect(code!.format, BarcodeFormat.qrCode);
    });

    test('returns null when nothing usable is present', () {
      expect(pickScannedCode(const <Barcode>[], at), isNull);
      expect(
        pickScannedCode(const <Barcode>[
          Barcode(format: BarcodeFormat.code128, rawValue: '123'),
          Barcode(format: BarcodeFormat.ean8, rawValue: null),
        ], at),
        isNull,
      );
    });
  });
}
