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
}
