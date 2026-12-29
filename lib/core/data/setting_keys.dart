/// Keys of the local `settings` table (device-only state, never exported).
abstract final class SettingKeys {
  static const String profileId = 'profile_id';
  static const String onboardingDone = 'onboarding_done';

  /// Lower bound (epoch ms at profile creation) of verdict versions for this
  /// profile, so a reinstalled device with the same stable author id never
  /// writes versions below its old group data (ADR-048).
  static const String verdictVersionFloor = 'verdict_version_floor';
  static const String defaultSpace = 'default_space';

  /// UI / notification language: 'system' (default), 'ru' or 'en'.
  static const String appLanguage = 'app_language';

  /// Accent palette id (AppAccent.id; default 'forest').
  static const String appAccent = 'app_accent';

  /// Theme mode: 'system' (default), 'light' or 'dark'.
  static const String appThemeMode = 'app_theme_mode';
  static const String reminderEnabled = 'reminder_enabled';

  /// Reminder window as minutes from midnight (half-hour slots, ADR-055).
  static const String reminderStartMinute = 'reminder_start_minute';
  static const String reminderEndMinute = 'reminder_end_minute';

  /// Legacy hour-only window keys (pre-v0.21); read as a fallback only.
  static const String reminderStartHour = 'reminder_start_hour';
  static const String reminderEndHour = 'reminder_end_hour';

  /// Set once D2 ("Нельзя развидеть") has been confirmed.
  static const String lockWarned = 'lock_warned';

  /// Last successful personal backup export (ISO-8601 UTC), baseline for the
  /// first reminder and the snooze deadline until the user delays it (ADR-046).
  static const String lastPersonalBackupAt = 'last_personal_backup_at';
  static const String backupReminderBaseline = 'backup_reminder_baseline';
  static const String backupReminderSnoozedUntil = 'backup_reminder_snoozed_until';

  /// JSON map groupId -> GroupManifest for all local groups (ADR-031).
  static const String groupManifests = 'group_manifests';

  /// Currently selected group id ('' means no/last personal context).
  static const String activeGroupId = 'active_group_id';

  /// Persisted Personal/Group pane ('personal' or 'group').
  static const String activeSpace = 'active_space';
  static const String lastImportAt = 'last_import_at';

  /// Locally active shopping lists (JSON array of ids, never exported, ADR-055).
  static const String activeShoppingListIds = 'active_shopping_list_ids';

  /// Currently targeted active shopping list (scanner, never exported). Also
  /// the legacy single-active value read as a fallback for old installs.
  static const String activeShoppingListId = 'active_shopping_list_id';

  /// The first-product guide on the empty Products tab was dismissed ("Later").
  static const String ftueFirstProductDismissed = 'ftue_first_product_dismissed';

  /// Last catalog sort order (`CatalogSort.name`), local-only.
  static const String catalogSort = 'catalog_sort';
}
