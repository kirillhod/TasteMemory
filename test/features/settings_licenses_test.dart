import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/features/settings/licenses_screen.dart';
import 'package:tastememory/features/settings/settings_screen.dart';

import '../support/test_harness.dart';

void main() {
  setUpTestHarness();

  Future<void> openLicenses(WidgetTester tester, TestHarness h) async {
    await tester.pumpWidget(wrapApp(h, const SettingsScreen()));
    await settleDatabase(tester);
    await tester.ensureVisible(find.text('О приложении'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('О приложении'));
    await tester.pumpAndSettle();
    final Finder tile = find.text('Лицензии открытого ПО');
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();
  }

  testWidgets('settings About opens compact licenses screen and full license text', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    await openLicenses(tester, h);

    expect(find.byType(LicensesScreen), findsOneWidget);
    expect(find.textContaining('Apache License 2.0'), findsWidgets);
    expect(find.textContaining('Open Food Facts'), findsWidgets);

    final Finder full = find.text('Полный текст лицензии Apache-2.0');
    await tester.ensureVisible(full);
    await tester.pumpAndSettle();
    await tester.tap(full);
    await tester.pumpAndSettle();

    expect(find.byType(LicenseTextScreen), findsOneWidget);
    expect(find.textContaining('Apache License'), findsWidgets);
    expect(find.textContaining('Version 2.0'), findsWidgets);
    expect(find.textContaining('TasteMemory'), findsWidgets);
    await unmountApp(tester);
  });

  testWidgets('third-party libraries entry opens Flutter license page', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    await openLicenses(tester, h);

    final Finder thirdParty = find.text('Сторонние библиотеки');
    await tester.ensureVisible(thirdParty);
    await tester.pumpAndSettle();
    await tester.tap(thirdParty);
    await tester.pumpAndSettle();

    expect(find.byType(LicensePage), findsOneWidget);
    await unmountApp(tester);
  });
}
