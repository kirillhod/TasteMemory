import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../features/scanner/application/startup_channel.dart';

/// Platform reminder operations, behind an interface so the queue logic and
/// widget tests never touch the notification plugin.
abstract class ReminderGateway {
  /// Whether notifications are allowed right now.
  Future<bool> notificationsEnabled();

  /// Shows the system permission prompt (Android 13+). Returns the answer.
  Future<bool> requestPermission();

  /// Schedules ONE daily INEXACT reminder at the start of the chosen window
  /// (minutes from midnight, ADR-055) with the already localized [title]/[body]
  /// (the app language drives the text). No exact-alarm permission is ever
  /// requested (SPEC S4, test case 14).
  Future<void> scheduleDailyReminder({
    required int startMinutes,
    required int endMinutes,
    required String title,
    required String body,
    required String channelName,
    required String channelDescription,
  });

  Future<void> cancelReminders();
}

/// Real implementation: flutter_local_notifications + timezone.
///
/// The reminder is a repeating daily notification with
/// [AndroidScheduleMode.inexactAllowWhileIdle]: Android may delay it, but never
/// fires it before the window start. The plugin's boot receiver reschedules it
/// after a reboot (see AndroidManifest.xml).
class LocalReminderGateway implements ReminderGateway {
  static const int reminderId = 1919;
  static const String _channelId = 'try_queue_reminder';

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  bool _tzReady = false;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  Future<void> _ensureInitialized() async {
    if (!_tzReady) {
      tz_data.initializeTimeZones();
      try {
        final String? name = await readTimeZoneName();
        if (name != null && name.isNotEmpty) {
          tz.setLocalLocation(tz.getLocation(name));
        }
      } on Object {
        // Unknown zone name: keep UTC (only shifts the reminder time).
      }
      _tzReady = true;
    }
    if (!_initialized) {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      _initialized = true;
    }
  }

  @override
  Future<bool> notificationsEnabled() async {
    await _ensureInitialized();
    return await _android?.areNotificationsEnabled() ?? false;
  }

  @override
  Future<bool> requestPermission() async {
    await _ensureInitialized();
    return await _android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> scheduleDailyReminder({
    required int startMinutes,
    required int endMinutes,
    required String title,
    required String body,
    required String channelName,
    required String channelDescription,
  }) async {
    await _ensureInitialized();
    final int startHour = startMinutes ~/ 60;
    final int startMinute = startMinutes % 60;
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime next = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      startHour,
      startMinute,
    );
    if (!next.isAfter(now)) {
      next = next.add(const Duration(days: 1));
    }
    await _plugin.zonedSchedule(
      id: reminderId,
      title: title,
      body: body,
      scheduledDate: next,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          channelName,
          channelDescription: channelDescription,
        ),
      ),
      // INEXACT on purpose: no SCHEDULE_EXACT_ALARM / USE_EXACT_ALARM.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'try_queue',
    );
  }

  @override
  Future<void> cancelReminders() async {
    await _ensureInitialized();
    await _plugin.cancel(id: reminderId);
  }
}
