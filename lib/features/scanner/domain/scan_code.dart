import 'package:flutter/foundation.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// A single code accepted by the scanner pipeline.
///
/// Camera decodes keep the raw value from the plugin and the decoded [format].
/// Manual entry is routed separately (outside this pipeline) after GTIN
/// validation and normalization (SPEC §2).
@immutable
class ScannedCode {
  const ScannedCode({
    required this.value,
    required this.format,
    required this.capturedAt,
  });

  final String value;

  /// Decoded barcode format, or `null` when unknown.
  final BarcodeFormat? format;

  final DateTime capturedAt;

  @override
  String toString() => 'ScannedCode(value: $value, format: $format)';
}
