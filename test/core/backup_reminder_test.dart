import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/features/settings/backup_reminder.dart';

void main() {
  final DateTime now = DateTime.utc(2026, 12, 25, 12);

  test('never backed up: not due before 14 days from baseline, due after (ADR-046)', () {
    final BackupReminderStatus fresh = evaluateBackupReminder(
      now: now,
      baselineAt: now.subtract(const Duration(days: 13)),
    );
    expect(fresh.neverBackedUp, isTrue);
    expect(fresh.due, isFalse);

    final BackupReminderStatus old = evaluateBackupReminder(
      now: now,
      baselineAt: now.subtract(const Duration(days: 14)),
    );
    expect(old.due, isTrue);

    final BackupReminderStatus noBaseline = evaluateBackupReminder(now: now);
    expect(noBaseline.due, isFalse);
  });

  test('last backup older than 14 days is due, recent is not', () {
    final BackupReminderStatus recent = evaluateBackupReminder(
      now: now,
      lastBackupAt: now.subtract(const Duration(days: 13, hours: 23)),
      baselineAt: now.subtract(const Duration(days: 100)),
    );
    expect(recent.due, isFalse);
    expect(recent.neverBackedUp, isFalse);
    expect(recent.lastBackupAt, isNotNull);

    final BackupReminderStatus old = evaluateBackupReminder(
      now: now,
      lastBackupAt: now.subtract(const Duration(days: 14)),
    );
    expect(old.due, isTrue);
  });

  test('snooze suppresses the reminder until the snooze deadline', () {
    final BackupReminderStatus snoozed = evaluateBackupReminder(
      now: now,
      lastBackupAt: now.subtract(const Duration(days: 30)),
      snoozedUntil: now.add(const Duration(days: 7)),
    );
    expect(snoozed.due, isFalse);
    // Settings still shows the overdue status independent of the snooze.
    expect(snoozed.overdue, isTrue);

    final BackupReminderStatus expired = evaluateBackupReminder(
      now: now,
      lastBackupAt: now.subtract(const Duration(days: 30)),
      snoozedUntil: now.subtract(const Duration(seconds: 1)),
    );
    expect(expired.due, isTrue);
    expect(expired.overdue, isTrue);
    expect(expired.neverBackedUp, isFalse);

    final BackupReminderStatus fresh = evaluateBackupReminder(
      now: now,
      lastBackupAt: now.subtract(const Duration(days: 3)),
    );
    expect(fresh.due, isFalse);
    expect(fresh.overdue, isFalse);
  });

  test('parseBackupTime handles ISO values and blanks', () {
    expect(parseBackupTime(null), isNull);
    expect(parseBackupTime(''), isNull);
    expect(parseBackupTime('not a date'), isNull);
    expect(parseBackupTime('2026-12-25T12:00:00.000Z'), now);
  });
}
