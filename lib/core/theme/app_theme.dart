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

/// Shared corner radii used by theme components and custom surfaces.
abstract final class AppRadii {
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double pill = 999;
}

/// Semantic warning/star colours that keep WCAG AA contrast in both themes.
abstract final class AppSemanticColors {
  /// Deep amber-brown on light surfaces (contrast ≥ 4.5:1 with white).
  static const Color lightWarning = Color(0xFF8A4B00);

  /// Bright amber on dark surfaces (contrast > 8:1 with dark surfaces).
  static const Color darkWarning = Color(0xFFFBBF24);

  static Color warningFor(Brightness brightness) =>
      brightness == Brightness.light ? lightWarning : darkWarning;

  static Color starFor(Brightness brightness) => warningFor(brightness);
}

extension AppSemanticColorScheme on ColorScheme {
  Color get warning => AppSemanticColors.warningFor(brightness);
  Color get star => AppSemanticColors.starFor(brightness);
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
    const ButtonStyle button48 = ButtonStyle(
      minimumSize: WidgetStatePropertyAll<Size>(Size(64, 48)),
    );
    const ButtonStyle compactButton48 = ButtonStyle(
      minimumSize: WidgetStatePropertyAll<Size>(Size(48, 48)),
    );
    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      visualDensity: VisualDensity.standard,
      filledButtonTheme: const FilledButtonThemeData(style: button48),
      elevatedButtonTheme: const ElevatedButtonThemeData(style: button48),
      outlinedButtonTheme: const OutlinedButtonThemeData(style: button48),
      textButtonTheme: const TextButtonThemeData(style: compactButton48),
      iconButtonTheme: const IconButtonThemeData(style: compactButton48),
      cardTheme: CardThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.sm)),
      ),
    );
  }
}
