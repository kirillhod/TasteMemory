import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/data/setting_keys.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/providers.dart';
import 'package:tastememory/core/ui/reminder_time.dart';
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

List<Override> _fakePicker(TestHarness h) => <Override>[
  reminderTimePickerProvider.overrideWithValue(h.timePicker.pick),
];

List<Override> _realPicker() => <Override>[
  reminderTimePickerProvider.overrideWithValue(showReminderTimePicker),
];

void main() {
  setUpTestHarness();

  testWidgets('Try page has one reminder settings control and opens settings anchored at Reminders (ADR-055)', (
    WidgetTester tester,
  ) async {
    final TestHarness h = await _prepare(tester, viewport: const Size(400, 800));

    await tester.pumpWidget(
      wrapApp(h, const TryQueuePage(), alwaysUse24HourFormat: true),
    );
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

  testWidgets('time fields open a picker and accept arbitrary minutes (ADR-058)', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = await _prepare(tester);
    await h.repo.setSetting(SettingKeys.reminderStartMinute, '${7 * 60}');
    await h.repo.setSetting(SettingKeys.reminderEndMinute, '${12 * 60}');

    await tester.pumpWidget(
      wrapApp(
        h,
        const SettingsScreen(),
        alwaysUse24HourFormat: true,
        overrides: _fakePicker(h),
      ),
    );
    await settleDatabase(tester);

    expect(find.byType(DropdownButton<int>), findsNothing);
    expect(find.text('с 07:00'), findsOneWidget);
    expect(find.text('до 12:00'), findsOneWidget);

    // Start 07:00 -> 07:15 (arbitrary minute).
    h.timePicker.nextTime = const TimeOfDay(hour: 7, minute: 15);
    await tester.tap(find.byKey(const ValueKey<String>('reminderStartField')));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(h.timePicker.calls, 1);
    expect(h.timePicker.lastInitialMinutes, 7 * 60);
    expect(await h.repo.getSetting(SettingKeys.reminderStartMinute), '${7 * 60 + 15}');
    expect(await h.repo.getSetting(SettingKeys.reminderEndMinute), '${12 * 60}');
    expect(find.text('с 07:15'), findsOneWidget);

    // End 12:00 -> 12:05.
    h.timePicker.nextTime = const TimeOfDay(hour: 12, minute: 5);
    await tester.tap(find.byKey(const ValueKey<String>('reminderEndField')));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(h.timePicker.lastInitialMinutes, 12 * 60);
    expect(await h.repo.getSetting(SettingKeys.reminderEndMinute), '${12 * 60 + 5}');
    expect(find.text('до 12:05'), findsOneWidget);

    // An end before the start is rejected with an honest message.
    h.timePicker.nextTime = const TimeOfDay(hour: 6, minute: 0);
    await tester.tap(find.byKey(const ValueKey<String>('reminderEndField')));
    await tester.pumpAndSettle();
    expect(find.text('Время окончания должно быть позже времени начала'), findsOneWidget);
    expect(await h.repo.getSetting(SettingKeys.reminderEndMinute), '${12 * 60 + 5}');
    await drainSnackBars(tester);

    // Midnight as end means 24:00 (end of the same day).
    h.timePicker.nextTime = const TimeOfDay(hour: 0, minute: 0);
    await tester.tap(find.byKey(const ValueKey<String>('reminderEndField')));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(await h.repo.getSetting(SettingKeys.reminderEndMinute), '1440');
    expect(find.text('до 00:00'), findsOneWidget);
    await unmountApp(tester);
  });

  testWidgets('phone 12-hour setting formats labels and opens a 12-hour picker even in Russian (ADR-058)', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = await _prepare(tester);
    await tester.pumpWidget(
      wrapApp(
        h,
        const TryQueuePage(),
        alwaysUse24HourFormat: false,
        overrides: _realPicker(),
      ),
    );
    await settleDatabase(tester);
    expect(find.text('Напоминаем с 7:00 PM до 9:00 PM'), findsOneWidget);

    await tester.tap(find.text('Настройки напоминаний'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('с 7:00 PM'), findsOneWidget);
    expect(find.text('до 9:00 PM'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('reminderStartField')));
    await tester.pumpAndSettle();
    // Material time picker shows AM/PM and localized Russian text in 12h mode.
    expect(find.text('AM'), findsOneWidget);
    expect(find.text('PM'), findsWidgets);
    expect(find.textContaining('19:00'), findsNothing);
    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    await unmountApp(tester);
  });

  testWidgets('phone 24-hour setting opens a 24-hour picker without AM/PM (ADR-058)', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = await _prepare(tester);
    await tester.pumpWidget(
      wrapApp(
        h,
        const SettingsScreen(),
        alwaysUse24HourFormat: true,
        overrides: _realPicker(),
      ),
    );
    await settleDatabase(tester);
    expect(find.text('с 19:00'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('reminderStartField')));
    await tester.pumpAndSettle();
    expect(find.text('AM'), findsNothing);
    expect(find.text('PM'), findsNothing);
    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    await unmountApp(tester);
  });

  testWidgets('00:30–03:00 night window is shown on the banner and scheduled at 00:30 (ADR-055)', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = await _prepare(tester);
    await h.repo.setSetting(SettingKeys.reminderStartMinute, '30');
    await h.repo.setSetting(SettingKeys.reminderEndMinute, '180');

    await tester.pumpWidget(
      wrapApp(h, const TryQueuePage(), alwaysUse24HourFormat: true),
    );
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
