import 'dart:ui' show Color;

/// Palette of the always-dark scanner surface (camera preview + overlays).
///
/// Kept outside [ColorScheme] on purpose: the scanner stays dark even in the
/// light theme, and only its accent follows the chosen app accent (ADR-061).
abstract final class ScannerColors {
  /// Brand accent on top of the camera preview.
  static const Color accent = Color(0xFF5EE6A8);

  /// "Recognised / good" feedback.
  static const Color success = Color(0xFF4ADE80);

  /// "Not recognised / bad" feedback.
  static const Color danger = Color(0xFFF87171);

  /// Camera surface behind the preview and the camera error view.
  static const Color background = Color(0xFF000000);

  /// Transparent start of the bottom control gradient.
  static const Color transparent = Color(0x00000000);

  /// Primary text and icons on top of the camera preview.
  static const Color onSurface = Color(0xFFFFFFFF);

  /// Secondary labels (helper text, zoom percent, sub-hints): white 70 %.
  static const Color muted = Color(0xB3FFFFFF);

  /// Disabled / decorative icons (camera error icon): white 54 %.
  static const Color faint = Color(0x8AFFFFFF);

  /// Hairline borders and inactive slider track: white 24 %.
  static const Color outline = Color(0x3DFFFFFF);

  /// Thin outline around the scan frame: white 35 %.
  static const Color frameOutline = Color(0x59FFFFFF);

  /// Text shadow over the live camera preview.
  static const Color hintShadow = Color(0xDD000000);

  /// Context pill background over the preview (black 62 %).
  static const Color scrim = Color(0x9E000000);

  /// Dimmed area outside the scan frame (black 45 %).
  static const Color dim = Color(0x73000000);

  /// Bottom control gradient: transparent -> mid (black 85 %) -> background.
  static const Color gradientMid = Color(0xD9000000);

  /// Starting-camera indicator panel (black 60 %).
  static const Color panel = Color(0x99000000);
}
