import 'package:mobile_scanner/mobile_scanner.dart';

import 'scan_code.dart';

/// The fixed set of formats TasteMemory decodes (SPEC §2 / S2).
///
/// Everything else (Code 128, ITF, Aztec, PDF417, …) is ignored by the scanner
/// plugin itself: the formats list is passed to ML Kit, so unsupported codes do
/// not even produce a detection event.
const List<BarcodeFormat> kScanFormats = <BarcodeFormat>[
  BarcodeFormat.ean13,
  BarcodeFormat.ean8,
  BarcodeFormat.upcA,
  BarcodeFormat.upcE,
  BarcodeFormat.dataMatrix,
  BarcodeFormat.qrCode,
];

/// Whether [format] belongs to the fixed TasteMemory format set.
bool isSupportedScanFormat(BarcodeFormat format) =>
    kScanFormats.contains(format);

/// Short human-readable label for a decoded format.
String scanFormatLabel(BarcodeFormat format) => switch (format) {
  BarcodeFormat.ean13 => 'EAN-13',
  BarcodeFormat.ean8 => 'EAN-8',
  BarcodeFormat.upcA => 'UPC-A',
  BarcodeFormat.upcE => 'UPC-E',
  BarcodeFormat.dataMatrix => 'DataMatrix',
  BarcodeFormat.qrCode => 'QR',
  _ => format.name,
};

/// All supported barcodes with a non-empty payload, in detection order.
List<ScannedCode> scannedCodesFromBarcodes(
  Iterable<Barcode> barcodes,
  DateTime capturedAt,
) {
  final List<ScannedCode> codes = <ScannedCode>[];
  for (final Barcode barcode in barcodes) {
    final String? value = barcode.rawValue;
    if (value == null || value.isEmpty) {
      continue;
    }
    if (!isSupportedScanFormat(barcode.format)) {
      continue;
    }
    codes.add(
      ScannedCode(
        value: value,
        format: barcode.format,
        capturedAt: capturedAt,
      ),
    );
  }
  return codes;
}

/// Picks the first camera barcode that TasteMemory supports and that carries a
/// non-empty payload. Returns `null` when a frame contains nothing usable.
ScannedCode? pickScannedCode(Iterable<Barcode> barcodes, DateTime capturedAt) {
  final List<ScannedCode> codes = scannedCodesFromBarcodes(
    barcodes,
    capturedAt,
  );
  return codes.isEmpty ? null : codes.first;
}
