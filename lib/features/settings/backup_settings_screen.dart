import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/ui/readable_width.dart';
import '../../l10n/generated/app_localizations.dart';
import 'backup_reminder.dart';
import 'personal_backup.dart';

String _formatBackupDate(BuildContext context, DateTime local) =>
    MaterialLocalizations.of(context).formatCompactDate(local);

/// Settings sub-page: personal backup status and export buttons.
class BackupSettingsScreen extends ConsumerWidget {
  const BackupSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final BackupReminderStatus backupReminder = ref.watch(backupReminderProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsBackupTileTitle)),
      body: ReadableWidth(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(l10n.settingsBackupPersonal, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(l10n.settingsBackupPersonalNote, style: theme.textTheme.bodySmall?.copyWith(height: 1.35)),
              const SizedBox(height: 12),
              Text(
                backupReminder.lastBackupAt == null
                    ? l10n.settingsBackupNever
                    : (backupReminder.overdue
                          ? l10n.settingsBackupLastOverdue(
                              _formatBackupDate(context, backupReminder.lastBackupAt!.toLocal()),
                            )
                          : l10n.settingsBackupLast(
                              _formatBackupDate(context, backupReminder.lastBackupAt!.toLocal()),
                            )),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: backupReminder.overdue
                      ? theme.colorScheme.error
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  FilledButton.icon(
                    onPressed: () => backupPersonalFlow(context, ref, withPhotos: true),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(l10n.settingsBackupPersonalWithPhotos),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => backupPersonalFlow(context, ref, withPhotos: false),
                    icon: const Icon(Icons.download_outlined),
                    label: Text(l10n.settingsBackupPersonalJson),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
