import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/theme/app_theme.dart';

void main() {
  test('theme provides shared card and input component shapes', () {
    for (final ThemeData theme in <ThemeData>[AppTheme.light(), AppTheme.dark()]) {
      final RoundedRectangleBorder cardShape =
          theme.cardTheme.shape! as RoundedRectangleBorder;
      expect(cardShape.borderRadius, BorderRadius.circular(AppRadii.md));

      final OutlineInputBorder inputBorder =
          theme.inputDecorationTheme.border! as OutlineInputBorder;
      expect(inputBorder.borderRadius, BorderRadius.circular(AppRadii.sm));

      final ButtonStyle filled = theme.filledButtonTheme.style!;
      expect(
        filled.minimumSize!.resolve(<WidgetState>{}),
        const Size(64, 48),
      );
      expect(
        theme.iconButtonTheme.style!.minimumSize!.resolve(<WidgetState>{}),
        const Size(48, 48),
      );
    }
  });

  test('theme provides a typography scale and shared component themes', () {
    for (final ThemeData theme in <ThemeData>[AppTheme.light(), AppTheme.dark()]) {
      final ColorScheme scheme = theme.colorScheme;
      final TextTheme text = theme.textTheme;

      expect(text.titleLarge?.fontWeight, FontWeight.w700);
      expect(text.titleMedium?.fontWeight, FontWeight.w700);
      expect(text.titleSmall?.fontWeight, FontWeight.w600);
      expect(text.bodyMedium?.height, 1.4);
      expect(text.bodySmall?.color, scheme.onSurfaceVariant);
      expect(text.labelSmall?.color, scheme.onSurfaceVariant);
      expect(text.labelLarge?.fontWeight, FontWeight.w600);

      expect(theme.appBarTheme.elevation, 0);
      expect(theme.appBarTheme.titleTextStyle?.fontSize, 22);
      expect(theme.appBarTheme.backgroundColor, scheme.surface);

      final RoundedRectangleBorder dialogShape =
          theme.dialogTheme.shape! as RoundedRectangleBorder;
      expect(dialogShape.borderRadius, BorderRadius.circular(AppRadii.lg));
      expect(theme.dialogTheme.titleTextStyle?.fontWeight, FontWeight.w700);
      expect(theme.dialogTheme.contentTextStyle?.fontSize, text.bodyMedium?.fontSize);

      final RoundedRectangleBorder snackShape =
          theme.snackBarTheme.shape! as RoundedRectangleBorder;
      expect(snackShape.borderRadius, BorderRadius.circular(AppRadii.sm));
      expect(theme.snackBarTheme.backgroundColor, scheme.inverseSurface);
      expect(theme.snackBarTheme.contentTextStyle?.color, scheme.onInverseSurface);

      final RoundedRectangleBorder chipShape =
          theme.chipTheme.shape! as RoundedRectangleBorder;
      expect(chipShape.borderRadius, BorderRadius.circular(AppRadii.sm));
      expect(theme.listTileTheme.subtitleTextStyle?.color, scheme.onSurfaceVariant);
      expect(theme.dividerTheme.color, scheme.outlineVariant);
      expect(theme.inputDecorationTheme.labelStyle?.color, scheme.onSurfaceVariant);
    }
  });
}
