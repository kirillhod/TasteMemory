import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/features/onboarding/onboarding_screen.dart';
import 'package:tastememory/features/settings/settings_screen.dart';
import 'package:tastememory/features/verdict/presentation/product_card_screen.dart';

import '../support/test_harness.dart';

void main() {
  setUpTestHarness();

  void wide(WidgetTester tester) {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('primary content stays readable on a wide screen', (WidgetTester tester) async {
    wide(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    await seedPersonalVerdict(
      h,
      gtin: '04605825007430',
      name: 'Milk',
      value: VerdictValue.buy,
      stars: 3,
    );

    await tester.pumpWidget(wrapApp(h, const SettingsScreen()));
    await settleDatabase(tester);
    expect(tester.getSize(find.byType(SingleChildScrollView)).width, lessThanOrEqualTo(720));
    await unmountApp(tester);

    await tester.pumpWidget(wrapApp(h, const ProductCardScreen(productRef: '04605825007430')));
    await settleDatabase(tester);
    expect(tester.getSize(find.byType(ListView)).width, lessThanOrEqualTo(720));
    await unmountApp(tester);

    await tester.pumpWidget(wrapApp(h, const OnboardingScreen()));
    await settleDatabase(tester);
    expect(tester.getSize(find.byType(SingleChildScrollView)).width, lessThanOrEqualTo(560));
    await unmountApp(tester);
  });
}
