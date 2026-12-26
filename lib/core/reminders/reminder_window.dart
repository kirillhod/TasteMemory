import '../data/setting_keys.dart';

/// Daily reminder window in local time with half-hour granularity (ADR-055).
///
/// The window is stored as minutes from midnight (`reminder_start_minute`,
/// `reminder_end_minute`); old installs with hour-only keys are read as a
/// fallback. The end may be `24:00` (1440) and must be later than the start:
/// windows crossing midnight are intentionally not supported because the
/// reminder is scheduled once a day at the start of the window.
class ReminderWindow {
  const ReminderWindow({
    required this.startMinutes,
    required this.endMinutes,
  });

  static const int stepMinutes = 30;
  static const int dayMinutes = 24 * 60;
  static const int defaultStartMinutes = 19 * 60;
  static const int defaultEndMinutes = 21 * 60;
  static const int lastStartMinutes = dayMinutes - stepMinutes;

  final int startMinutes;
  final int endMinutes;

  int get startHour => startMinutes ~/ 60;
  int get startMinute => startMinutes % 60;
  int get endHour => endMinutes ~/ 60;
  int get endMinute => endMinutes % 60;

  String get startLabel => formatMinutes(startMinutes);
  String get endLabel => formatMinutes(endMinutes);

  static String formatMinutes(int minutes) {
    final int hours = minutes ~/ 60;
    final int mins = minutes % 60;
    return '${hours.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')}';
  }

  static List<int> startOptions() => <int>[
    for (int minutes = 0; minutes <= lastStartMinutes; minutes += stepMinutes) minutes,
  ];

  static List<int> endOptions(int startMinutes) => <int>[
    for (int minutes = startMinutes + stepMinutes; minutes <= dayMinutes; minutes += stepMinutes)
      minutes,
  ];

  static ReminderWindow fromSettings(Map<String, String>? settings) {
    final int? newStart = _parse(settings?[SettingKeys.reminderStartMinute]);
    final int? newEnd = _parse(settings?[SettingKeys.reminderEndMinute]);
    final int? legacyStartHour = _parse(settings?[SettingKeys.reminderStartHour]);
    final int? legacyEndHour = _parse(settings?[SettingKeys.reminderEndHour]);
    int start = newStart ?? (legacyStartHour == null ? defaultStartMinutes : legacyStartHour * 60);
    int end = newEnd ?? (legacyEndHour == null ? defaultEndMinutes : legacyEndHour * 60);
    if (!_isValidStart(start)) {
      start = defaultStartMinutes;
    }
    if (!_isValidEnd(end)) {
      end = defaultEndMinutes;
    }
    if (end <= start) {
      end = start + stepMinutes > dayMinutes ? dayMinutes : start + stepMinutes;
    }
    return ReminderWindow(startMinutes: start, endMinutes: end);
  }

  ReminderWindow withStart(int value) {
    int start = value;
    if (!_isValidStart(start)) {
      start = defaultStartMinutes;
    }
    int end = endMinutes;
    if (!_isValidEnd(end) || end <= start) {
      end = start + stepMinutes > dayMinutes ? dayMinutes : start + stepMinutes;
    }
    return ReminderWindow(startMinutes: start, endMinutes: end);
  }

  ReminderWindow withEnd(int value) {
    int end = value;
    if (!_isValidEnd(end) || end <= startMinutes) {
      end = startMinutes + stepMinutes > dayMinutes ? dayMinutes : startMinutes + stepMinutes;
    }
    return ReminderWindow(startMinutes: startMinutes, endMinutes: end);
  }

  static int? _parse(String? raw) {
    final String? trimmed = raw?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return int.tryParse(trimmed);
  }

  static bool _isValidStart(int minutes) =>
      minutes >= 0 && minutes <= lastStartMinutes && minutes % stepMinutes == 0;

  static bool _isValidEnd(int minutes) =>
      minutes >= stepMinutes && minutes <= dayMinutes && minutes % stepMinutes == 0;
}
