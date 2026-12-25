import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/app_license.dart';
import 'package:tastememory/features/settings/settings_screen.dart';

import '../support/test_harness.dart';

void main() {
  setUpTestHarness();

  testWidgets('settings About opens open-source licenses with app license', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    registerAppLicenses();
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);

    await tester.pumpWidget(wrapApp(h, const SettingsScreen()));
    await settleDatabase(tester);

    final Finder tile = find.text('Лицензии открытого ПО');
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();

    expect(find.byType(LicensePage), findsOneWidget);
    expect(find.text('TasteMemory'), findsWidgets);
    expect(find.textContaining('Apache License'), findsWidgets);
    await unmountApp(tester);
  });
}
