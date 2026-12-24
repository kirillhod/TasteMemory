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

  /// Legacy single-group manifest JSON (read for migration only).
  static const String groupManifest = 'group_manifest';

  /// JSON map groupId -> GroupManifest for all local groups (ADR-031).
  static const String groupManifests = 'group_manifests';

  /// Currently selected group id ('' means no/last personal context).
  static const String activeGroupId = 'active_group_id';

  /// Persisted Personal/Group pane ('personal' or 'group').
  static const String activeSpace = 'active_space';
  static const String lastImportAt = 'last_import_at';

  /// Locally active shopping list id (shopping mode, never exported).
  static const String activeShoppingListId = 'active_shopping_list_id';
}
