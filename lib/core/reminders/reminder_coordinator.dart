import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/app_localizations.dart';
import '../data/setting_keys.dart';
import '../l10n/app_locale.dart';
import '../models/models.dart';
import '../providers.dart';
import 'reminder_gateway.dart';

/// Keeps the scheduled reminder in sync with settings and the try queue:
/// one inexact daily reminder at the window start when reminders are enabled,
/// notifications are allowed and the queue is not empty; otherwise nothing.
///
/// Not a background service: it runs whenever the app is in memory (on start,
/// on settings change, on queue change). The OS holds the scheduled alarm, and
/// the flutter_local_notifications boot receiver reschedules it after reboot.
class ReminderCoordinator {
  ReminderCoordinator(this._ref);

  final Ref _ref;
  Future<void> _chain = Future<void>.value();

  void start() {
    _ref.listen<AsyncValue<Map<String, String>>>(
      settingsProvider,
      (_, _) => unawaited(syncNow()),
    );
    _ref.listen<AsyncValue<List<TryEntry>>>(
      tryItemsProvider,
      (_, _) => unawaited(syncNow()),
    );
    unawaited(syncNow());
  }

  /// Requests the notification permission (Android 13+) and reschedules.
  Future<bool> requestPermission() async {
    final bool granted = await _ref.read(reminderGatewayProvider).requestPermission();
    await syncNow();
    return granted;
  }

  Future<bool> notificationsEnabled() =>
      _ref.read(reminderGatewayProvider).notificationsEnabled();

  /// Serialized so that a slow earlier call cannot overwrite a newer state:
  /// every queued sync re-reads the latest settings and queue length.
  Future<void> syncNow() {
    _chain = _chain.then((_) => _sync()).catchError((Object _) {});
    return _chain;
  }

  Future<void> _sync() async {
    final Map<String, String>? settings = _ref.read(settingsProvider).value;
    if (settings == null || settings[SettingKeys.onboardingDone] != '1') {
      return;
    }
    final ReminderGateway gateway = _ref.read(reminderGatewayProvider);
    final bool enabled = settings[SettingKeys.reminderEnabled] != '0';
    final int startHour = int.tryParse(settings[SettingKeys.reminderStartHour] ?? '') ?? 19;
    final int endHour = int.tryParse(settings[SettingKeys.reminderEndHour] ?? '') ?? 21;
    final int pending = (_ref.read(tryItemsProvider).value ?? const <TryEntry>[])
        .where((TryEntry t) => t.status == TryStatus.pending)
        .length;

    if (!enabled || pending == 0) {
      await gateway.cancelReminders();
      return;
    }
    final bool allowed = await gateway.notificationsEnabled();
    if (!allowed) {
      await gateway.cancelReminders();
      return;
    }
    // Notification texts follow the app language (same in-app setting as the UI).
    final Locale locale = resolveEffectiveLocale(
      settings[SettingKeys.appLanguage],
      WidgetsBinding.instance.platformDispatcher.locale,
      AppLocalizations.supportedLocales,
    );
    final AppLocalizations l10n = lookupAppLocalizations(locale);
    await gateway.scheduleDailyReminder(
      startHour: startHour,
      endHour: endHour,
      title: l10n.reminderNotificationTitle,
      body: l10n.reminderNotificationBody,
      channelName: l10n.reminderChannelName,
      channelDescription: l10n.reminderChannelDescription,
    );
  }
}
