import 'dart:ui' show Color;

/// Palette of the always-dark scanner surface (camera preview + overlays).
abstract final class ScannerColors {
  /// Brand accent on top of the camera preview.
  static const Color accent = Color(0xFF5EE6A8);

  /// "Recognised / good" feedback.
  static const Color success = Color(0xFF4ADE80);

  /// "Not recognised / bad" feedback.
  static const Color danger = Color(0xFFF87171);
}
