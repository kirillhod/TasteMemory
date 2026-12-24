import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/app.dart';

void main() {
  const List<Locale> supported = <Locale>[Locale('en'), Locale('ru')];

  group('resolveAppLocale', () {
    test('uses Russian for Russian devices', () {
      expect(resolveAppLocale(const Locale('ru', 'RU'), supported), const Locale('ru'));
    });

    test('uses English for English devices (en stub)', () {
      expect(resolveAppLocale(const Locale('en', 'US'), supported), const Locale('en'));
    });

    test('falls back to Russian for unsupported languages', () {
      expect(resolveAppLocale(const Locale('de', 'DE'), supported), const Locale('ru'));
      expect(resolveAppLocale(const Locale('kk', 'KZ'), supported), const Locale('ru'));
    });

    test('falls back to Russian when the device locale is unknown', () {
      expect(resolveAppLocale(null, supported), const Locale('ru'));
    });
  });

  group('resolveEffectiveLocale (in-app language setting)', () {
    test('system setting follows the device language', () {
      expect(
        resolveEffectiveLocale(appLanguageSystem, const Locale('en', 'US'), supported),
        const Locale('en'),
      );
      expect(
        resolveEffectiveLocale(null, const Locale('ru', 'RU'), supported),
        const Locale('ru'),
      );
      expect(
        resolveEffectiveLocale('unknown', const Locale('de', 'DE'), supported),
        const Locale('ru'),
      );
    });

    test('explicit ru/en overrides the device language', () {
      expect(
        resolveEffectiveLocale('en', const Locale('ru', 'RU'), supported),
        const Locale('en'),
      );
      expect(
        resolveEffectiveLocale('ru', const Locale('en', 'US'), supported),
        const Locale('ru'),
      );
    });
  });
}
