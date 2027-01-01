import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/setting_keys.dart';
import '../../core/providers.dart';
import '../../core/reminders/reminder_window.dart';
import '../../core/ui/readable_width.dart';
import '../../core/ui/reminder_time.dart';
import '../../l10n/generated/app_localizations.dart';

/// Settings sub-page: "To try" reminder switch, window and notification state.
class RemindersSettingsScreen extends ConsumerWidget {
  const RemindersSettingsScreen({super.key});

  Future<void> _setReminderEnabled(WidgetRef ref, bool value) async {
    await ref.read(repositoryProvider).setSetting(SettingKeys.reminderEnabled, value ? '1' : '0');
    if (value) {
      await ref.read(reminderCoordinatorProvider).requestPermission();
      ref.invalidate(notificationsEnabledProvider);
    }
  }

  Future<void> _saveReminderWindow(WidgetRef ref, ReminderWindow window) async {
    final repo = ref.read(repositoryProvider);
    await repo.setSetting(SettingKeys.reminderStartMinute, '${window.startMinutes}');
    await repo.setSetting(SettingKeys.reminderEndMinute, '${window.endMinutes}');
  }

  Future<void> _pickReminderStart(
    BuildContext context,
    WidgetRef ref,
    ReminderWindow window,
  ) async {
    final TimeOfDay? picked = await ref.read(reminderTimePickerProvider)(
      context,
      initialMinutes: window.startMinutes,
    );
    if (picked == null || !context.mounted) {
      return;
    }
    await _saveReminderWindow(ref, window.withStart(picked.hour * 60 + picked.minute));
  }

  Future<void> _pickReminderEnd(
    BuildContext context,
    WidgetRef ref,
    ReminderWindow window,
  ) async {
    final TimeOfDay? picked = await ref.read(reminderTimePickerProvider)(
      context,
      initialMinutes: window.endMinutes,
    );
    if (picked == null || !context.mounted) {
      return;
    }
    int minutes = picked.hour * 60 + picked.minute;
    // Midnight picked as the end means the end of the same day (24:00), also
    // when the start is 00:00 (a full-day window).
    if (minutes == 0) {
      minutes = ReminderWindow.dayMinutes;
    }
    if (minutes <= window.startMinutes) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).settingsReminderEndAfterStart)),
        );
      return;
    }
    await _saveReminderWindow(ref, window.withEnd(minutes));
  }

  Future<void> _askNotifications(WidgetRef ref) async {
    await ref.read(reminderCoordinatorProvider).requestPermission();
    ref.invalidate(notificationsEnabledProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final Map<String, String> settings =
        ref.watch(settingsProvider).value ?? const <String, String>{};
    final bool remindersEnabled = settings[SettingKeys.reminderEnabled] != '0';
    final ReminderWindow reminderWindow = ReminderWindow.fromSettings(settings);
    final bool? notificationsAllowed = ref.watch(notificationsEnabledProvider).value;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsRemindersSection)),
      body: ReadableWidth(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.settingsRemindersEnabled),
                value: remindersEnabled,
                onChanged: (bool value) => _setReminderEnabled(ref, value),
              ),
              const SizedBox(height: 4),
              Text(l10n.settingsReminderWindow, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: <Widget>[
                  OutlinedButton.icon(
                    key: const ValueKey<String>('reminderStartField'),
                    onPressed: () => _pickReminderStart(context, ref, reminderWindow),
                    icon: const Icon(Icons.schedule),
                    label: Text(
                      '${l10n.settingsReminderFrom} ${formatReminderTime(context, reminderWindow.startMinutes)}',
                    ),
                  ),
                  OutlinedButton.icon(
                    key: const ValueKey<String>('reminderEndField'),
                    onPressed: () => _pickReminderEnd(context, ref, reminderWindow),
                    icon: const Icon(Icons.schedule),
                    label: Text(
                      '${l10n.settingsReminderTo} ${formatReminderTime(context, reminderWindow.endMinutes)}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: <Widget>[
                  Icon(
                    notificationsAllowed == true
                        ? Icons.notifications_active_outlined
                        : Icons.notifications_off_outlined,
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      notificationsAllowed == true
                          ? l10n.settingsNotificationsOn
                          : l10n.settingsNotificationsOff,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
              if (notificationsAllowed != true)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => _askNotifications(ref),
                    child: Text(l10n.settingsRequestNotifications),
                  ),
                ),
              const SizedBox(height: 4),
              Text(l10n.settingsReminderNote, style: theme.textTheme.bodySmall?.copyWith(height: 1.35)),
            ],
          ),
        ),
      ),
    );
  }
}
