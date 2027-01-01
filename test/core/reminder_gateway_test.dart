import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:tastememory/core/reminders/reminder_gateway.dart';

void main() {
  setUpAll(tz_data.initializeTimeZones);

  test('daily occurrence keeps the wall-clock time across a DST transition', () {
    final tz.Location berlin = tz.getLocation('Europe/Berlin');
    // 2026-03-29 02:00 CET -> 03:00 CEST. Starting the evening before at 19:30
    // means the next 19:00 is already in summer time (UTC+2).
    final tz.TZDateTime now = tz.TZDateTime(berlin, 2026, 3, 28, 19, 30);
    final tz.TZDateTime next = nextDailyOccurrenceAt(berlin, now, 19, 0);
    expect(next.year, 2026);
    expect(next.month, 3);
    expect(next.day, 29);
    expect(next.hour, 19);
    expect(next.minute, 0);
    expect(next.timeZoneOffset, const Duration(hours: 2));
  });

  test('offset fallback schedules in the device zone, not UTC', () {
    // Wall clock at UTC+3 is 20:30, so the next 19:00 is tomorrow (16:00 UTC).
    final DateTime nowUtc = DateTime.utc(2026, 3, 28, 17, 30);
    final tz.TZDateTime next = nextDailyOccurrenceWithOffset(
      nowUtc,
      const Duration(hours: 3),
      19,
      0,
    );
    expect(next.toUtc(), DateTime.utc(2026, 3, 29, 16, 0));
  });

  test('offset fallback takes today when the time has not passed yet', () {
    // Wall clock at UTC+3 is 18:00; today's 19:00 is 16:00 UTC the same day.
    final DateTime nowUtc = DateTime.utc(2026, 3, 28, 15, 0);
    final tz.TZDateTime next = nextDailyOccurrenceWithOffset(
      nowUtc,
      const Duration(hours: 3),
      19,
      0,
    );
    expect(next.toUtc(), DateTime.utc(2026, 3, 28, 16, 0));
  });
}
