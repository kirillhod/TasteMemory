import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/theme/app_theme.dart';
import 'package:tastememory/core/ui/verdict_style.dart';

double _luminance(Color color) {
  double channel(double c) => c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(color.r) + 0.7152 * channel(color.g) + 0.0722 * channel(color.b);
}

double _contrast(Color a, Color b) {
  final double la = _luminance(a);
  final double lb = _luminance(b);
  final double hi = math.max(la, lb);
  final double lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  test('AppAccent.fromId falls back to forest and parses ids', () {
    expect(AppAccent.fromId(null), AppAccent.forest);
    expect(AppAccent.fromId('unknown'), AppAccent.forest);
    for (final AppAccent accent in AppAccent.values) {
      expect(AppAccent.fromId(accent.id), accent);
    }
    expect(AppAccent.values, hasLength(5));
    expect(AppTheme.seedColor, AppAccent.forest.seed);
  });

  test('all accent palettes keep readable contrast in light and dark themes', () {
    for (final AppAccent accent in AppAccent.values) {
      for (final ThemeData theme in <ThemeData>[
        AppTheme.light(accent: accent),
        AppTheme.dark(accent: accent),
      ]) {
        final ColorScheme scheme = theme.colorScheme;
        expect(
          _contrast(scheme.primary, scheme.onPrimary),
          greaterThanOrEqualTo(4.5),
          reason: 'primary/onPrimary for ${accent.id} ${theme.brightness}',
        );
        expect(
          _contrast(scheme.surface, scheme.onSurface),
          greaterThanOrEqualTo(4.5),
          reason: 'surface/onSurface for ${accent.id} ${theme.brightness}',
        );
        expect(
          _contrast(scheme.primaryContainer, scheme.onPrimaryContainer),
          greaterThanOrEqualTo(4.5),
          reason: 'primaryContainer/onPrimaryContainer for ${accent.id} ${theme.brightness}',
        );
        expect(
          _contrast(scheme.error, scheme.onError),
          greaterThanOrEqualTo(4.5),
          reason: 'error/onError for ${accent.id} ${theme.brightness}',
        );
      }
    }
  });

  test('verdict button foregrounds stay readable on all accents and both themes', () {
    for (final AppAccent accent in AppAccent.values) {
      for (final ThemeData theme in <ThemeData>[
        AppTheme.light(accent: accent),
        AppTheme.dark(accent: accent),
      ]) {
        final Brightness brightness = theme.brightness;
        final ColorScheme scheme = theme.colorScheme;
        for (final VerdictValue value in VerdictValue.values) {
          // Selected: white icon/label on the solid verdict color.
          expect(
            _contrast(Colors.white, verdictColor(value)),
            greaterThanOrEqualTo(4.5),
            reason: 'selected ${value.name} ${accent.id} $brightness',
          );
          // Unselected: ink on the tinted button background over the surface.
          final Color background = Color.alphaBlend(
            verdictColor(value).withValues(alpha: verdictButtonTintAlpha(brightness)),
            scheme.surface,
          );
          expect(
            _contrast(verdictButtonForeground(value, brightness), background),
            greaterThanOrEqualTo(4.5),
            reason: 'unselected ${value.name} ${accent.id} $brightness',
          );
          expect(
            _contrast(verdictButtonForeground(value, brightness), background),
            greaterThanOrEqualTo(7),
            reason: 'unselected ${value.name} ${accent.id} $brightness should be comfortable',
          );
        }
      }
    }
  });

  test('accent palettes are distinct', () {
    final Set<int> primaries = <int>{
      for (final AppAccent accent in AppAccent.values)
        AppTheme.light(accent: accent).colorScheme.primary.toARGB32(),
    };
    expect(primaries, hasLength(AppAccent.values.length));
  });
}
