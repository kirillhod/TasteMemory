import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/features/settings/settings_screen.dart';

import '../support/test_harness.dart';

void main() {
  setUpTestHarness();

  testWidgets('settings choices fit a narrow screen with large text without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 2400);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);

    await tester.pumpWidget(wrapApp(h, const SettingsScreen()));
    await settleDatabase(tester);
    await tester.ensureVisible(find.text('Оформление'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Оформление'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);

    // Language and theme use wrapping choice chips instead of equal-width
    // segmented buttons that broke words like "Системна/я".
    expect(find.byType(SegmentedButton<String>), findsNothing);
    expect(find.byType(SegmentedButton<ThemeMode>), findsNothing);
    await tester.ensureVisible(find.text('Как в системе'));
    await tester.pumpAndSettle();
    expect(find.text('Как в системе'), findsOneWidget);
    expect(find.text('Системная'), findsOneWidget);
    expect(find.text('Русский'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Choices still switch and persist.
    await tester.tap(find.text('Тёмная'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(await h.repo.getSetting('app_theme_mode'), 'dark');

    await unmountApp(tester);
  });

  testWidgets('settings home keeps compact profile/group rows on a narrow screen with large text', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 2400);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: true);
    await h.repo.createGroup(name: 'Семья');

    await tester.pumpWidget(wrapApp(h, const SettingsScreen()));
    await settleDatabase(tester);

    expect(find.byType(TextField), findsNWidgets(4));
    expect(find.text('Имя'), findsOneWidget);
    expect(find.text('Эмодзи'), findsOneWidget);
    expect(find.text('Название группы'), findsOneWidget);
    expect(find.text('Эмодзи группы'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await unmountApp(tester);
  });
}
