import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/data/setting_keys.dart';
import 'package:tastememory/core/reminders/reminder_window.dart';

void main() {
  group('ReminderWindow (ADR-055)', () {
    test('defaults to 19:00–21:00 and reads legacy hour-only settings', () {
      final ReminderWindow defaults = ReminderWindow.fromSettings(null);
      expect(defaults.startMinutes, 19 * 60);
      expect(defaults.endMinutes, 21 * 60);
      expect(defaults.startLabel, '19:00');
      expect(defaults.endLabel, '21:00');

      final ReminderWindow legacy = ReminderWindow.fromSettings(<String, String>{
        SettingKeys.reminderStartHour: '20',
        SettingKeys.reminderEndHour: '22',
      });
      expect(legacy.startMinutes, 20 * 60);
      expect(legacy.endMinutes, 22 * 60);
    });

    test('new minute keys support morning and night windows', () {
      final ReminderWindow night = ReminderWindow.fromSettings(<String, String>{
        SettingKeys.reminderStartMinute: '30',
        SettingKeys.reminderEndMinute: '180',
      });
      expect(night.startLabel, '00:30');
      expect(night.endLabel, '03:00');
      expect(night.startHour, 0);
      expect(night.startMinute, 30);

      final ReminderWindow morning = ReminderWindow.fromSettings(<String, String>{
        SettingKeys.reminderStartMinute: '${7 * 60}',
        SettingKeys.reminderEndMinute: '${12 * 60}',
      });
      expect(morning.startLabel, '07:00');
      expect(morning.endLabel, '12:00');

      // New keys win over the legacy fallback.
      final ReminderWindow mixed = ReminderWindow.fromSettings(<String, String>{
        SettingKeys.reminderStartHour: '19',
        SettingKeys.reminderEndHour: '21',
        SettingKeys.reminderStartMinute: '420',
        SettingKeys.reminderEndMinute: '720',
      });
      expect(mixed.startLabel, '07:00');
      expect(mixed.endLabel, '12:00');
    });

    test('invalid or reversed windows are normalized to valid slots', () {
      final ReminderWindow reversed = ReminderWindow.fromSettings(<String, String>{
        SettingKeys.reminderStartMinute: '${12 * 60}',
        SettingKeys.reminderEndMinute: '${7 * 60}',
      });
      expect(reversed.startMinutes, 12 * 60);
      expect(reversed.endMinutes, 12 * 60 + 30);

      final ReminderWindow late = ReminderWindow.fromSettings(<String, String>{
        SettingKeys.reminderStartMinute: '${23 * 60 + 30}',
        SettingKeys.reminderEndMinute: '${23 * 60}',
      });
      expect(late.startLabel, '23:30');
      expect(late.endLabel, '24:00');

      final ReminderWindow bogus = ReminderWindow.fromSettings(<String, String>{
        SettingKeys.reminderStartMinute: 'abc',
        SettingKeys.reminderEndMinute: '9999',
      });
      expect(bogus.startMinutes, ReminderWindow.defaultStartMinutes);
      expect(bogus.endMinutes, ReminderWindow.defaultEndMinutes);
    });

    test('options cover the day in half-hour steps and moving the start fixes the end', () {
      final List<int> starts = ReminderWindow.startOptions();
      expect(starts.first, 0);
      expect(starts.last, 23 * 60 + 30);
      expect(starts, hasLength(48));
      expect(starts.indexOf(30), 1);

      final List<int> ends = ReminderWindow.endOptions(30);
      expect(ends.first, 60);
      expect(ends.last, 24 * 60);

      const ReminderWindow evening = ReminderWindow(
        startMinutes: 19 * 60,
        endMinutes: 21 * 60,
      );
      final ReminderWindow late = evening.withStart(22 * 60);
      expect(late.startLabel, '22:00');
      expect(late.endLabel, '22:30');
      final ReminderWindow night = evening.withStart(30);
      expect(night.startLabel, '00:30');
      expect(night.endLabel, '21:00');
      final ReminderWindow end = evening.withEnd(18 * 60);
      expect(end.endMinutes, 19 * 60 + 30);
    });
  });
}
