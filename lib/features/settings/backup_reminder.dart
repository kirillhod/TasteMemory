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
    required this.overdue,
    required this.neverBackedUp,
    this.lastBackupAt,
  });

  /// Whether the catalog card reminder should be shown (respects snooze).
  final bool due;

  /// Whether the last backup is older than the interval, independent of
  /// snooze (Settings always shows this status).
  final bool overdue;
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
  bool staleFrom(DateTime? from) {
    if (from == null) {
      return false;
    }
    return nowUtc.difference(from.toUtc()).inDays >= kBackupReminderIntervalDays;
  }

  final bool overdue = lastBackupAt != null
      ? staleFrom(lastBackupAt)
      : staleFrom(baselineAt);
  final bool snoozed =
      snoozedUntil != null && nowUtc.isBefore(snoozedUntil.toUtc());
  return BackupReminderStatus(
    due: overdue && !snoozed,
    overdue: overdue,
    neverBackedUp: lastBackupAt == null,
    lastBackupAt: lastBackupAt,
  );
}

/// Next instant at which [evaluateBackupReminder] can change its result for
/// unchanged settings: either the 14-day deadline or the snooze deadline.
/// Returns `null` when only a settings write (backup/snooze reset) can change
/// it.
DateTime? nextBackupReminderChange({
  required DateTime now,
  DateTime? lastBackupAt,
  DateTime? baselineAt,
  DateTime? snoozedUntil,
}) {
  final DateTime nowUtc = now.toUtc();
  final DateTime? from = (lastBackupAt ?? baselineAt)?.toUtc();
  final List<DateTime> candidates = <DateTime>[];
  if (from != null) {
    final DateTime dueAt = from.add(
      const Duration(days: kBackupReminderIntervalDays),
    );
    if (nowUtc.isBefore(dueAt)) {
      candidates.add(dueAt);
    }
  }
  if (snoozedUntil != null) {
    final DateTime until = snoozedUntil.toUtc();
    if (nowUtc.isBefore(until)) {
      candidates.add(until);
    }
  }
  if (candidates.isEmpty) {
    return null;
  }
  candidates.sort();
  return candidates.first;
}
