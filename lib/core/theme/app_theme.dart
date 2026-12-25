import 'package:material_ui/material_ui.dart';

/// Curated accent palettes for Material 3 [ColorScheme.fromSeed]. Seeds are
/// chosen to stay legible in both light and dark themes.
enum AppAccent {
  forest('forest', Color(0xFF006D4E)),
  ocean('ocean', Color(0xFF1565C0)),
  plum('plum', Color(0xFF6A3D9A)),
  terracotta('terracotta', Color(0xFFB0512F)),
  graphite('graphite', Color(0xFF455A64));

  const AppAccent(this.id, this.seed);

  final String id;
  final Color seed;

  static AppAccent fromId(String? id) {
    for (final AppAccent accent in values) {
      if (accent.id == id) {
        return accent;
      }
    }
    return forest;
  }
}

/// Material 3 theme for TasteMemory.
abstract final class AppTheme {
  /// Deep green: calm, "food / fresh" association, high contrast with white.
  static const Color seedColor = Color(0xFF006D4E);

  static ThemeData light({AppAccent accent = AppAccent.forest}) =>
      _build(Brightness.light, accent);

  static ThemeData dark({AppAccent accent = AppAccent.forest}) =>
      _build(Brightness.dark, accent);

  static ThemeData _build(Brightness brightness, AppAccent accent) {
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: accent.seed,
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      visualDensity: VisualDensity.standard,
    );
  }
}
