/// Backup reminder rules (ADR-046): remind after 14 days without a personal
/// backup (or since the reminder baseline if none was ever made); "Later"
/// snoozes the in-app card for 7 days. Settings always shows the last-backup
/// status independently of the snooze.
const int kBackupReminderIntervalDays = 14;
const int kBackupSnoozeDays = 7;

DateTime? parseBackupTime(String? value) {
  if (value == null || value.trim().isEmpty) {
    return null;
  }
  return DateTime.tryParse(value)?.toUtc();
}

class BackupReminderStatus {
  const BackupReminderStatus({
    required this.due,
    required this.neverBackedUp,
    this.lastBackupAt,
  });

  final bool due;
  final bool neverBackedUp;
  final DateTime? lastBackupAt;
}

BackupReminderStatus evaluateBackupReminder({
  required DateTime now,
  DateTime? lastBackupAt,
  DateTime? baselineAt,
  DateTime? snoozedUntil,
}) {
  final DateTime nowUtc = now.toUtc();
  if (snoozedUntil != null && nowUtc.isBefore(snoozedUntil.toUtc())) {
    return BackupReminderStatus(
      due: false,
      neverBackedUp: lastBackupAt == null,
      lastBackupAt: lastBackupAt,
    );
  }
  bool staleFrom(DateTime? from) {
    if (from == null) {
      return false;
    }
    return nowUtc.difference(from.toUtc()).inDays >= kBackupReminderIntervalDays;
  }

  final bool due = lastBackupAt != null
      ? staleFrom(lastBackupAt)
      : staleFrom(baselineAt);
  return BackupReminderStatus(
    due: due,
    neverBackedUp: lastBackupAt == null,
    lastBackupAt: lastBackupAt,
  );
}
