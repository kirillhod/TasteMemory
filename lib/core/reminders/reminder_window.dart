import '../data/setting_keys.dart';

/// Daily reminder window in local time with minute precision (ADR-058).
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

  static const int dayMinutes = 24 * 60;
  static const int defaultStartMinutes = 19 * 60;
  static const int defaultEndMinutes = 21 * 60;

  final int startMinutes;
  final int endMinutes;

  int get startHour => startMinutes ~/ 60;
  int get startMinute => startMinutes % 60;
  int get endHour => endMinutes ~/ 60;
  int get endMinute => endMinutes % 60;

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
      end = _endAfter(start);
    }
    return ReminderWindow(startMinutes: start, endMinutes: end);
  }

  ReminderWindow withStart(int value) {
    final int start = value.clamp(0, dayMinutes - 1);
    int end = endMinutes;
    if (end <= start) {
      end = _endAfter(start);
    }
    return ReminderWindow(startMinutes: start, endMinutes: end);
  }

  ReminderWindow withEnd(int value) {
    final int end = value.clamp(1, dayMinutes);
    if (end <= startMinutes) {
      return ReminderWindow(
        startMinutes: startMinutes,
        endMinutes: _endAfter(startMinutes),
      );
    }
    return ReminderWindow(startMinutes: startMinutes, endMinutes: end);
  }

  /// Default end when the start moves past the old end: one hour later, or
  /// 24:00 at the end of the day.
  static int _endAfter(int start) {
    final int end = start + 60;
    return end > dayMinutes ? dayMinutes : end;
  }

  static int? _parse(String? raw) {
    final String? trimmed = raw?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return int.tryParse(trimmed);
  }

  static bool _isValidStart(int minutes) => minutes >= 0 && minutes < dayMinutes;

  static bool _isValidEnd(int minutes) => minutes >= 1 && minutes <= dayMinutes;
}
