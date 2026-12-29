import 'package:material_ui/material_ui.dart';

/// Curated accent palettes for Material 3 [ColorScheme.fromSeed]. Seeds are
/// chosen to stay legible in both light and dark themes.
enum AppAccent {
  coral('coral', Color(0xFFF26D7A), DynamicSchemeVariant.fidelity),
  forest('forest', Color(0xFF006D4E)),
  ocean('ocean', Color(0xFF1565C0)),
  plum('plum', Color(0xFF6A3D9A)),
  terracotta('terracotta', Color(0xFFB0512F)),
  graphite('graphite', Color(0xFF455A64));

  const AppAccent(
    this.id,
    this.seed, [
    this.variant = DynamicSchemeVariant.tonalSpot,
  ]);

  final String id;
  final Color seed;

  /// Coral uses [DynamicSchemeVariant.fidelity] to keep its pink chroma; the
  /// default tonal-spot mapping turns it into a brownish rose close to terracotta.
  final DynamicSchemeVariant variant;

  /// Material 3 colour scheme generated for this accent.
  ColorScheme schemeFor(Brightness brightness) => ColorScheme.fromSeed(
    seedColor: seed,
    brightness: brightness,
    dynamicSchemeVariant: variant,
  );

  static AppAccent fromId(String? id) {
    for (final AppAccent accent in values) {
      if (accent.id == id) {
        return accent;
      }
    }
    return coral;
  }
}

/// Shared corner radii used by theme components and custom surfaces.
abstract final class AppRadii {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double pill = 999;
}

/// Semantic warning/star/success colours that keep WCAG AA contrast in both
/// themes.
abstract final class AppSemanticColors {
  /// Deep amber-brown on light surfaces (contrast ≥ 4.5:1 with white).
  static const Color lightWarning = Color(0xFF8A4B00);

  /// Bright amber on dark surfaces (contrast > 8:1 with dark surfaces).
  static const Color darkWarning = Color(0xFFFBBF24);

  /// Deep green on light surfaces, light green on dark surfaces.
  static const Color lightSuccess = Color(0xFF1B5E20);
  static const Color darkSuccess = Color(0xFFA5D6A7);

  static Color warningFor(Brightness brightness) =>
      brightness == Brightness.light ? lightWarning : darkWarning;

  static Color starFor(Brightness brightness) => warningFor(brightness);

  static Color successFor(Brightness brightness) =>
      brightness == Brightness.light ? lightSuccess : darkSuccess;
}

extension AppSemanticColorScheme on ColorScheme {
  Color get warning => AppSemanticColors.warningFor(brightness);
  Color get star => AppSemanticColors.starFor(brightness);
  Color get success => AppSemanticColors.successFor(brightness);
}

/// Material 3 theme for TasteMemory: colour scheme, typography scale and
/// shared component themes (app bar, dialogs, snackbars, sheets, chips,
/// lists, inputs, cards and 48 dp buttons).
abstract final class AppTheme {
  /// Brand coral, the default accent seed (matches the app logo gradient).
  static const Color seedColor = Color(0xFFF26D7A);

  static ThemeData light({AppAccent accent = AppAccent.coral}) =>
      _build(Brightness.light, accent);

  static ThemeData dark({AppAccent accent = AppAccent.coral}) =>
      _build(Brightness.dark, accent);

  static ThemeData _build(Brightness brightness, AppAccent accent) {
    final ColorScheme colorScheme = accent.schemeFor(brightness);
    final ThemeData base = ThemeData(
      colorScheme: colorScheme,
      visualDensity: VisualDensity.standard,
    );
    final TextTheme raw = base.textTheme;
    final TextTheme textTheme = raw.copyWith(
      headlineMedium: raw.headlineMedium?.copyWith(fontWeight: FontWeight.w700, height: 1.2),
      headlineSmall: raw.headlineSmall?.copyWith(fontWeight: FontWeight.w700, height: 1.25),
      titleLarge: raw.titleLarge?.copyWith(fontWeight: FontWeight.w700, height: 1.25),
      titleMedium: raw.titleMedium?.copyWith(fontWeight: FontWeight.w700, height: 1.3),
      titleSmall: raw.titleSmall?.copyWith(fontWeight: FontWeight.w600, height: 1.3),
      bodyLarge: raw.bodyLarge?.copyWith(height: 1.4),
      bodyMedium: raw.bodyMedium?.copyWith(height: 1.4),
      bodySmall: raw.bodySmall?.copyWith(
        height: 1.4,
        color: colorScheme.onSurfaceVariant,
      ),
      labelLarge: raw.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      labelMedium: raw.labelMedium?.copyWith(fontWeight: FontWeight.w600),
      labelSmall: raw.labelSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurfaceVariant,
      ),
    );

    const ButtonStyle button48 = ButtonStyle(
      minimumSize: WidgetStatePropertyAll<Size>(Size(64, 48)),
    );
    const ButtonStyle compactButton48 = ButtonStyle(
      minimumSize: WidgetStatePropertyAll<Size>(Size(48, 48)),
    );

    final ChipThemeData chipBase = ChipThemeData.fromDefaults(
      brightness: brightness,
      secondaryColor: colorScheme.secondary,
      labelStyle: textTheme.labelLarge ?? const TextStyle(),
    );
    final ChipThemeData chipTheme = chipBase.copyWith(
      backgroundColor: colorScheme.surfaceContainerLow,
      selectedColor: colorScheme.secondaryContainer,
      checkmarkColor: colorScheme.onSecondaryContainer,
      side: BorderSide(color: colorScheme.outlineVariant),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
    );

    return ThemeData(
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: colorScheme.surface,
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 2,
        surfaceTintColor: colorScheme.surfaceTint,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontSize: 22,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: IconThemeData(color: colorScheme.onSurface),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainerHigh,
        surfaceTintColor: colorScheme.surfaceTint,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
        titleTextStyle: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        contentTextStyle: textTheme.bodyMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onInverseSurface,
        ),
        actionTextColor: colorScheme.inversePrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        modalBackgroundColor: colorScheme.surfaceContainerLow,
        surfaceTintColor: colorScheme.surfaceTint,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
        ),
      ),
      chipTheme: chipTheme,
      listTileTheme: ListTileThemeData(
        iconColor: colorScheme.onSurfaceVariant,
        textColor: colorScheme.onSurface,
        titleTextStyle: textTheme.bodyLarge,
        subtitleTextStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
      ),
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
        labelStyle: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
        floatingLabelStyle: textTheme.bodySmall?.copyWith(color: colorScheme.primary),
        helperStyle: textTheme.bodySmall,
        hintStyle: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
        errorStyle: textTheme.bodySmall?.copyWith(color: colorScheme.error),
      ),
    );
  }
}
