import 'package:flutter/foundation.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// A single code accepted by the scanner pipeline.
///
/// Camera decodes keep the raw value from the plugin and the decoded [format].
/// Manual entry produces a code with [format] == null and the value normalized
/// to GTIN-14 (the product key, SPEC §2).
@immutable
class ScannedCode {
  const ScannedCode({
    required this.value,
    required this.format,
    required this.capturedAt,
  }) : isManual = false;

  /// Explicit user input: the value is a validated, normalized GTIN-14.
  const ScannedCode.manual({required this.value, required this.capturedAt})
    : format = null,
      isManual = true;

  final String value;

  /// `null` for manual entry.
  final BarcodeFormat? format;

  final DateTime capturedAt;

  final bool isManual;

  @override
  String toString() =>
      'ScannedCode(value: $value, format: $format, manual: $isManual)';
}
