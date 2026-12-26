import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/data/setting_keys.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/features/settings/settings_screen.dart';
import 'package:tastememory/features/try_queue/try_queue_page.dart';

import '../support/test_harness.dart';

const String gtinYogurt = '04605825007430';

Future<TestHarness> _prepare(WidgetTester tester, {Size? viewport}) async {
  if (viewport != null) {
    tester.view.physicalSize = viewport;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }
  final TestHarness h = TestHarness();
  addTearDown(h.close);
  await h.onboard(withFamily: false);
  final Product yogurt = await h.repo.quickAddProduct(gtin14: gtinYogurt, name: 'Йогурт');
  await h.repo.addTryItem(yogurt.ref);
  return h;
}

void main() {
  setUpTestHarness();

  testWidgets('Try page has one reminder settings control and opens settings anchored at Reminders (ADR-055)', (
    WidgetTester tester,
  ) async {
    final TestHarness h = await _prepare(tester, viewport: const Size(400, 800));

    await tester.pumpWidget(wrapApp(h, const TryQueuePage()));
    await settleDatabase(tester);
    expect(find.text('Напоминаем с 19:00 до 21:00'), findsOneWidget);
    // The old duplicate bell in the app bar is gone; only the banner button remains.
    expect(find.byIcon(Icons.notifications_outlined), findsNothing);
    expect(find.byTooltip('Настройки напоминаний'), findsNothing);
    expect(find.text('Настройки напоминаний'), findsOneWidget);

    await tester.tap(find.text('Настройки напоминаний'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.byType(SettingsScreen), findsOneWidget);

    // The Reminders section is on screen near the top, not below the fold.
    final Finder remindersTitle = find.text('Напоминания');
    expect(remindersTitle, findsOneWidget);
    expect(tester.getTopLeft(remindersTitle).dy, lessThan(180));
    final ScrollableState scrollable = tester.state<ScrollableState>(
      find.descendant(
        of: find.byType(SingleChildScrollView),
        matching: find.byType(Scrollable),
      ).first,
    );
    expect(scrollable.position.pixels, greaterThan(0));
    await unmountApp(tester);
  });

  testWidgets('settings allow morning and half-hour night reminder windows (ADR-055)', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = await _prepare(tester);
    await h.repo.setSetting(SettingKeys.reminderStartMinute, '${7 * 60}');
    await h.repo.setSetting(SettingKeys.reminderEndMinute, '${12 * 60}');

    await tester.pumpWidget(wrapApp(h, const SettingsScreen()));
    await settleDatabase(tester);

    List<DropdownButton<int>> dropdowns() =>
        tester.widgetList<DropdownButton<int>>(find.byType(DropdownButton<int>)).toList();
    expect(dropdowns(), hasLength(2));
    expect(dropdowns()[0].value, 7 * 60);
    expect(dropdowns()[1].value, 12 * 60);
    expect(find.text('07:00'), findsOneWidget);
    expect(find.text('12:00'), findsOneWidget);

    // Start 07:00 -> 07:30 is a half-hour slot.
    await tester.tap(find.byType(DropdownButton<int>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('07:30').last);
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(await h.repo.getSetting(SettingKeys.reminderStartMinute), '${7 * 60 + 30}');
    expect(await h.repo.getSetting(SettingKeys.reminderEndMinute), '${12 * 60}');

    // Moving the end before the start is not offered; changing it persists.
    await tester.tap(find.byType(DropdownButton<int>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('12:30').last);
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(await h.repo.getSetting(SettingKeys.reminderEndMinute), '${12 * 60 + 30}');
    expect(find.text('07:30'), findsOneWidget);
    expect(find.text('12:30'), findsOneWidget);
    await unmountApp(tester);
  });

  testWidgets('00:30–03:00 night window is shown on the banner and scheduled at 00:30 (ADR-055)', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = await _prepare(tester);
    await h.repo.setSetting(SettingKeys.reminderStartMinute, '30');
    await h.repo.setSetting(SettingKeys.reminderEndMinute, '180');

    await tester.pumpWidget(wrapApp(h, const TryQueuePage()));
    await settleDatabase(tester);
    expect(find.text('Напоминаем с 00:30 до 03:00'), findsOneWidget);
    expect(h.reminders.lastStartMinutes, 30);
    expect(h.reminders.lastEndMinutes, 180);

    // Clearing the new keys falls back to legacy hour-only values.
    await h.repo.setSetting(SettingKeys.reminderStartMinute, '');
    await h.repo.setSetting(SettingKeys.reminderEndMinute, '');
    await h.repo.setSetting(SettingKeys.reminderStartHour, '8');
    await h.repo.setSetting(SettingKeys.reminderEndHour, '11');
    await settleDatabase(tester);
    expect(find.text('Напоминаем с 08:00 до 11:00'), findsOneWidget);
    expect(h.reminders.lastStartMinutes, 8 * 60);
    expect(h.reminders.lastEndMinutes, 11 * 60);
    await unmountApp(tester);
  });
}
