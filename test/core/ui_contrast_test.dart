import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/theme/app_theme.dart';
import 'package:tastememory/core/ui/verdict_style.dart';

double _channel(double c) =>
    c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

double _luminance(Color color) =>
    0.2126 * _channel(color.r) + 0.7152 * _channel(color.g) + 0.0722 * _channel(color.b);

double _contrast(Color a, Color b) {
  final double la = _luminance(a);
  final double lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  test('semantic warning/star colours keep AA text contrast in both themes', () {
    for (final ThemeData theme in <ThemeData>[AppTheme.light(), AppTheme.dark()]) {
      final ColorScheme scheme = theme.colorScheme;
      for (final Color background in <Color>[
        scheme.surface,
        scheme.surfaceContainerHighest,
        scheme.surfaceContainerHigh,
      ]) {
        expect(
          _contrast(scheme.warning, background),
          greaterThanOrEqualTo(4.5),
          reason: 'warning on $background (${scheme.brightness})',
        );
        expect(
          _contrast(scheme.star, background),
          greaterThanOrEqualTo(4.5),
          reason: 'star on $background (${scheme.brightness})',
        );
        expect(
          _contrast(scheme.success, background),
          greaterThanOrEqualTo(4.5),
          reason: 'success on $background (${scheme.brightness})',
        );
      }
    }
  });

  test('verdict banners keep AA contrast with white text and icons', () {
    for (final VerdictValue value in VerdictValue.values) {
      expect(
        _contrast(verdictColor(value), Colors.white),
        greaterThanOrEqualTo(4.5),
        reason: '$value verdict banner',
      );
    }
  });
}
