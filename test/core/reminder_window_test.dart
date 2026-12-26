import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/data/setting_keys.dart';
import 'package:tastememory/core/reminders/reminder_window.dart';

void main() {
  group('ReminderWindow (ADR-055/058)', () {
    test('defaults to 19:00–21:00 and reads legacy hour-only settings', () {
      final ReminderWindow defaults = ReminderWindow.fromSettings(null);
      expect(defaults.startMinutes, 19 * 60);
      expect(defaults.endMinutes, 21 * 60);

      final ReminderWindow legacy = ReminderWindow.fromSettings(<String, String>{
        SettingKeys.reminderStartHour: '20',
        SettingKeys.reminderEndHour: '22',
      });
      expect(legacy.startMinutes, 20 * 60);
      expect(legacy.endMinutes, 22 * 60);
    });

    test('minute keys support arbitrary minutes, morning and night windows', () {
      final ReminderWindow night = ReminderWindow.fromSettings(<String, String>{
        SettingKeys.reminderStartMinute: '30',
        SettingKeys.reminderEndMinute: '180',
      });
      expect(night.startMinutes, 30);
      expect(night.endMinutes, 180);
      expect(night.startHour, 0);
      expect(night.startMinute, 30);

      final ReminderWindow odd = ReminderWindow.fromSettings(<String, String>{
        SettingKeys.reminderStartMinute: '${7 * 60 + 17}',
        SettingKeys.reminderEndMinute: '${12 * 60 + 43}',
      });
      expect(odd.startMinutes, 7 * 60 + 17);
      expect(odd.endMinutes, 12 * 60 + 43);

      // New keys win over the legacy fallback.
      final ReminderWindow mixed = ReminderWindow.fromSettings(<String, String>{
        SettingKeys.reminderStartHour: '19',
        SettingKeys.reminderEndHour: '21',
        SettingKeys.reminderStartMinute: '420',
        SettingKeys.reminderEndMinute: '720',
      });
      expect(mixed.startMinutes, 7 * 60);
      expect(mixed.endMinutes, 12 * 60);
    });

    test('invalid or reversed windows are normalized to valid minutes', () {
      final ReminderWindow reversed = ReminderWindow.fromSettings(<String, String>{
        SettingKeys.reminderStartMinute: '${12 * 60}',
        SettingKeys.reminderEndMinute: '${7 * 60}',
      });
      expect(reversed.startMinutes, 12 * 60);
      expect(reversed.endMinutes, 13 * 60);

      final ReminderWindow late = ReminderWindow.fromSettings(<String, String>{
        SettingKeys.reminderStartMinute: '${23 * 60 + 30}',
        SettingKeys.reminderEndMinute: '${23 * 60}',
      });
      expect(late.startMinutes, 23 * 60 + 30);
      expect(late.endMinutes, 24 * 60);

      final ReminderWindow bogus = ReminderWindow.fromSettings(<String, String>{
        SettingKeys.reminderStartMinute: 'abc',
        SettingKeys.reminderEndMinute: '9999',
      });
      expect(bogus.startMinutes, ReminderWindow.defaultStartMinutes);
      expect(bogus.endMinutes, ReminderWindow.defaultEndMinutes);
    });

    test('moving the start past the end picks one hour later; end can be 24:00', () {
      const ReminderWindow evening = ReminderWindow(
        startMinutes: 19 * 60,
        endMinutes: 21 * 60,
      );
      final ReminderWindow late = evening.withStart(22 * 60 + 15);
      expect(late.startMinutes, 22 * 60 + 15);
      expect(late.endMinutes, 23 * 60 + 15);
      final ReminderWindow night = evening.withStart(30);
      expect(night.startMinutes, 30);
      expect(night.endMinutes, 21 * 60);
      final ReminderWindow endOfDay = const ReminderWindow(
        startMinutes: 23 * 60 + 30,
        endMinutes: 24 * 60,
      ).withStart(23 * 60 + 45);
      expect(endOfDay.endMinutes, 24 * 60);
      final ReminderWindow end = evening.withEnd(18 * 60);
      expect(end.endMinutes, 20 * 60);
    });
  });
}
