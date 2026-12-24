import 'package:material_ui/material_ui.dart';

/// Material 3 theme for TasteMemory.
abstract final class AppTheme {
  /// Deep green: calm, "food / fresh" association, high contrast with white.
  static const Color seedColor = Color(0xFF006D4E);

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      visualDensity: VisualDensity.standard,
    );
  }
}
