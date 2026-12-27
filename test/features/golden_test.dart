import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/features/settings/settings_screen.dart';
import 'package:tastememory/features/verdict/presentation/product_card_screen.dart';

import '../support/test_harness.dart';

/// Golden screenshots of representative screens. Widget tests use the bundled
/// FlutterTest font, so these goldens lock layout, spacing, colour roles and
/// component shapes rather than glyph outlines; real-device screenshots are
/// reviewed separately.
void main() {
  setUpTestHarness();

  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    required ThemeMode mode,
  }) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false, name: 'Tester');
    await seedPersonalVerdict(
      h,
      gtin: '04605825007430',
      name: 'Milk',
      value: VerdictValue.buy,
      stars: 4,
      note: 'Fresh',
    );
    await tester.pumpWidget(
      wrapApp(h, screen, themeMode: mode),
    );
    await settleDatabase(tester);
    expect(tester.takeException(), isNull);
  }

  testWidgets('golden: product card verdict editor (light)', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      const ProductCardScreen(productRef: '04605825007430'),
      mode: ThemeMode.light,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/product_card_light.png'),
    );
    await unmountApp(tester);
  });

  testWidgets('golden: product card verdict editor (dark)', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      const ProductCardScreen(productRef: '04605825007430'),
      mode: ThemeMode.dark,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/product_card_dark.png'),
    );
    await unmountApp(tester);
  });

  testWidgets('golden: settings home (light)', (WidgetTester tester) async {
    await pumpScreen(tester, const SettingsScreen(), mode: ThemeMode.light);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/settings_light.png'),
    );
    await unmountApp(tester);
  });
}
