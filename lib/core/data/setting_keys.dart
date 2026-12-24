/// Keys of the local `settings` table (device-only state, never exported).
abstract final class SettingKeys {
  static const String profileId = 'profile_id';
  static const String onboardingDone = 'onboarding_done';
  static const String defaultSpace = 'default_space';

  /// UI / notification language: 'system' (default), 'ru' or 'en'.
  static const String appLanguage = 'app_language';
  static const String reminderEnabled = 'reminder_enabled';
  static const String reminderStartHour = 'reminder_start_hour';
  static const String reminderEndHour = 'reminder_end_hour';

  /// Set once D2 ("Нельзя развидеть") has been confirmed.
  static const String lockWarned = 'lock_warned';

  /// JSON of the local GroupManifest (the single "Семья" group).
  static const String groupManifest = 'group_manifest';
  static const String lastImportAt = 'last_import_at';
}
