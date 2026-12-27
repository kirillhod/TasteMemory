import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_info.dart';
import '../../core/data/setting_keys.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/reminders/reminder_window.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/avatar_emoji_fields.dart';
import '../../core/ui/confirm_dialog.dart';
import '../../core/ui/reminder_time.dart';
import '../../core/ui/emoji_input.dart';
import '../../core/ui/readable_width.dart';
import '../../l10n/generated/app_localizations.dart';
import 'backup_reminder.dart';
import 'licenses_screen.dart';
import 'personal_backup.dart';
import 'trust_info_screen.dart';
import '../../core/ui/app_error.dart';

/// Optional landing section when opening settings from a shortcut (ADR-055).
enum SettingsSection { top, reminders }

/// S7 settings: profile, reminder window (default 19–21), trust model, OFF
/// attribution and personal backup.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key, this.initialSection = SettingsSection.top});

  final SettingsSection initialSection;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _emoji = TextEditingController();
  final TextEditingController _groupName = TextEditingController();
  final TextEditingController _groupEmoji = TextEditingController(text: kDefaultGroupEmoji);
  final ScrollController _scroll = ScrollController();
  final GlobalKey _remindersKey = GlobalKey();
  String? _avatar;
  String? _groupAvatar;
  String? _seededGroupId;
  bool _groupError = false;
  bool _groupBusy = false;
  bool _seeded = false;
  bool _busy = false;
  bool _allowPop = false;
  bool _scrolledToInitialSection = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialSection != SettingsSection.top) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToInitialSection());
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _emoji.dispose();
    _groupName.dispose();
    _groupEmoji.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToInitialSection() {
    if (!mounted || _scrolledToInitialSection) {
      return;
    }
    final BuildContext? target = _remindersKey.currentContext;
    if (target == null) {
      return;
    }
    _scrolledToInitialSection = true;
    Scrollable.ensureVisible(
      target,
      alignment: 0.04,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
    );
  }

  void _snack(String text) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _saveProfile(AuthorProfile me) async {
    if (_busy) {
      return;
    }
    _busy = true;
    final AppLocalizations l10n = AppLocalizations.of(context);
    try {
      final String emoji = _emoji.text.trim().isEmpty
          ? normalizeEmoji(me.emoji)
          : normalizeEmoji(_emoji.text);
      await ref.read(repositoryProvider).updateProfile(
        name: _name.text,
        emoji: emoji,
        avatar: _avatar,
      );
      _snack(l10n.settingsProfileSaved);
    } on Object catch (error) {
      _snack(appErrorMessage(l10n, error));
    } finally {
      _busy = false;
    }
  }

  Future<void> _setReminderEnabled(bool value) async {
    await ref.read(repositoryProvider).setSetting(SettingKeys.reminderEnabled, value ? '1' : '0');
    if (value) {
      await ref.read(reminderCoordinatorProvider).requestPermission();
      ref.invalidate(notificationsEnabledProvider);
    }
  }

  Future<void> _pickReminderStart(ReminderWindow window) async {
    final TimeOfDay? picked = await ref.read(reminderTimePickerProvider)(
      context,
      initialMinutes: window.startMinutes,
    );
    if (picked == null || !mounted) {
      return;
    }
    await _saveReminderWindow(window.withStart(picked.hour * 60 + picked.minute));
  }

  Future<void> _pickReminderEnd(ReminderWindow window) async {
    final TimeOfDay? picked = await ref.read(reminderTimePickerProvider)(
      context,
      initialMinutes: window.endMinutes,
    );
    if (picked == null || !mounted) {
      return;
    }
    int minutes = picked.hour * 60 + picked.minute;
    // Midnight picked as the end means the end of the same day (24:00).
    if (minutes == 0 && window.startMinutes > 0) {
      minutes = ReminderWindow.dayMinutes;
    }
    if (minutes <= window.startMinutes) {
      _snack(AppLocalizations.of(context).settingsReminderEndAfterStart);
      return;
    }
    await _saveReminderWindow(window.withEnd(minutes));
  }

  Future<void> _saveReminderWindow(ReminderWindow window) async {
    final repo = ref.read(repositoryProvider);
    await repo.setSetting(SettingKeys.reminderStartMinute, '${window.startMinutes}');
    await repo.setSetting(SettingKeys.reminderEndMinute, '${window.endMinutes}');
  }

  Future<void> _askNotifications() async {
    await ref.read(reminderCoordinatorProvider).requestPermission();
    ref.invalidate(notificationsEnabledProvider);
  }

  Future<void> _setLanguage(String value) async {
    await ref.read(repositoryProvider).setSetting(SettingKeys.appLanguage, value);
  }

  Future<void> _setThemeMode(ThemeMode mode) async {
    final String value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await ref.read(repositoryProvider).setSetting(SettingKeys.appThemeMode, value);
  }

  Future<void> _setAccent(AppAccent accent) async {
    await ref.read(repositoryProvider).setSetting(SettingKeys.appAccent, accent.id);
  }

  Future<void> _saveGroup() async {
    if (_groupBusy) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (_groupName.text.trim().isEmpty) {
      setState(() => _groupError = true);
      return;
    }
    setState(() {
      _groupError = false;
      _groupBusy = true;
    });
    try {
      await ref.read(repositoryProvider).updateGroupProfile(
        name: _groupName.text,
        emoji: normalizeEmoji(_groupEmoji.text, fallback: kDefaultGroupEmoji),
        avatar: _groupAvatar,
      );
      _snack(l10n.settingsGroupSaved);
    } on Object catch (error) {
      _snack(appErrorMessage(l10n, error));
    } finally {
      if (mounted) {
        setState(() => _groupBusy = false);
      }
    }
  }

  Future<void> _backupPersonal() async {
    await backupPersonalFlow(context, ref, withPhotos: false);
  }

  Future<void> _backupPersonalWithPhotos() async {
    await backupPersonalFlow(context, ref, withPhotos: true);
  }

  bool _profileDirty(AuthorProfile? me) {
    if (me == null) {
      return false;
    }
    final String emoji = _emoji.text.trim().isEmpty
        ? normalizeEmoji(me.emoji)
        : normalizeEmoji(_emoji.text);
    return _name.text.trim() != me.name.trim() ||
        emoji != normalizeEmoji(me.emoji) ||
        _avatar != me.avatar;
  }

  bool _groupDirty(GroupManifest? manifest) {
    if (manifest == null) {
      return false;
    }
    final String emoji = normalizeEmoji(_groupEmoji.text, fallback: kDefaultGroupEmoji);
    return _groupName.text.trim() != manifest.name.trim() ||
        emoji != normalizeEmoji(manifest.emoji, fallback: kDefaultGroupEmoji) ||
        _groupAvatar != manifest.avatar;
  }

  Future<void> _confirmDiscard() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool discard = await showConfirmDialog(
      context,
      title: l10n.settingsUnsavedTitle,
      body: l10n.settingsUnsavedBody,
      confirmLabel: l10n.cardUnsavedNoteDiscard,
      cancelLabel: l10n.cardUnsavedNoteStay,
    );
    if (!discard || !mounted) {
      return;
    }
    setState(() => _allowPop = true);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final AuthorProfile? me = ref.watch(myProfileProvider);
    final GroupManifest? manifest = ref.watch(manifestProvider);
    if (manifest != null && _seededGroupId != manifest.groupId) {
      _seededGroupId = manifest.groupId;
      _groupName.text = manifest.name;
      _groupEmoji.text = manifest.emoji;
      _groupAvatar = manifest.avatar;
    }
    if (!_seeded && me != null) {
      _seeded = true;
      _name.text = me.name;
      _emoji.text = normalizeEmoji(me.emoji);
      _avatar = me.avatar;
    }
    final Map<String, String> settings = ref.watch(settingsProvider).value ?? const <String, String>{};
    final bool remindersEnabled = settings[SettingKeys.reminderEnabled] != '0';
    final ReminderWindow reminderWindow = ReminderWindow.fromSettings(settings);
    final bool? notificationsAllowed = ref.watch(notificationsEnabledProvider).value;
    final String rawLanguage = settings[SettingKeys.appLanguage] ?? appLanguageSystem;
    final String language = rawLanguage == 'ru' || rawLanguage == 'en' ? rawLanguage : appLanguageSystem;
    final ThemeMode themeMode = ref.watch(appThemeModeProvider);
    final AppAccent currentAccent = ref.watch(appAccentProvider);
    final BackupReminderStatus backupReminder = ref.watch(backupReminderProvider);
    final bool profileDirty = _profileDirty(me);
    final bool groupDirty = _groupDirty(manifest);
    final bool hasUnsaved = profileDirty || groupDirty;

    Widget buildReminderSection() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _SectionTitle(l10n.settingsRemindersSection, key: _remindersKey),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.settingsRemindersEnabled),
            value: remindersEnabled,
            onChanged: _setReminderEnabled,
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
                onPressed: () => _pickReminderStart(reminderWindow),
                icon: const Icon(Icons.schedule),
                label: Text(
                  '${l10n.settingsReminderFrom} ${formatReminderTime(context, reminderWindow.startMinutes)}',
                ),
              ),
              OutlinedButton.icon(
                key: const ValueKey<String>('reminderEndField'),
                onPressed: () => _pickReminderEnd(reminderWindow),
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
                onPressed: _askNotifications,
                child: Text(l10n.settingsRequestNotifications),
              ),
            ),
          const SizedBox(height: 4),
          Text(l10n.settingsReminderNote, style: theme.textTheme.bodySmall?.copyWith(height: 1.35)),
          const Divider(height: 32),
        ],
      );
    }

    return PopScope(
      canPop: _allowPop || !hasUnsaved,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) {
          unawaited(_confirmDiscard());
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.settingsTitle)),
        body: ReadableWidth(
          child: SingleChildScrollView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
          _SectionTitle(l10n.settingsProfileSection),
          TextField(
            controller: _name,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.settingsNameLabel,
            ),
          ),
          const SizedBox(height: 16),
          AvatarEmojiFields(
            emojiController: _emoji,
            avatar: _avatar,
            onAvatarChanged: (String? value) => setState(() => _avatar = value),
            onChanged: () => setState(() {}),
            emojiLabel: l10n.settingsEmojiLabel,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.tonal(
              onPressed: me == null || _busy || !profileDirty ? null : () => _saveProfile(me),
              child: Text(l10n.settingsSaveProfile),
            ),
          ),
          const Divider(height: 32),

          _SectionTitle(l10n.settingsGroupSection),
          if (manifest == null)
            Text(l10n.settingsGroupEmpty, style: theme.textTheme.bodySmall)
          else ...<Widget>[
            TextField(
              controller: _groupName,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.settingsGroupNameLabel,
                errorText: _groupError ? l10n.settingsGroupNameRequired : null,
              ),
              onChanged: (_) {
                if (_groupError) {
                  setState(() => _groupError = false);
                } else {
                  setState(() {});
                }
              },
            ),
            const SizedBox(height: 16),
            AvatarEmojiFields(
              emojiController: _groupEmoji,
              avatar: _groupAvatar,
              onAvatarChanged: (String? value) => setState(() => _groupAvatar = value),
              onChanged: () => setState(() {}),
              emojiLabel: l10n.groupEmojiLabel,
              quickEmojis: kGroupQuickEmojis,
              fallbackEmoji: kDefaultGroupEmoji,
            ),
            const SizedBox(height: 6),
            Text(
              l10n.settingsGroupId(manifest.groupId),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
                fontFamily: 'monospace',
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonal(
                onPressed: _groupBusy || !groupDirty ? null : _saveGroup,
                child: Text(l10n.settingsSaveGroup),
              ),
            ),
          ],
          const Divider(height: 32),

          _SectionTitle(l10n.settingsLanguageSection),
          _ChoiceWrap<String>(
            selected: language,
            onSelected: _setLanguage,
            options: <_ChoiceOption<String>>[
              _ChoiceOption<String>(appLanguageSystem, l10n.languageSystem),
              _ChoiceOption<String>('ru', l10n.languageRussian),
              _ChoiceOption<String>('en', l10n.languageEnglish),
            ],
          ),
          const Divider(height: 32),

          _SectionTitle(l10n.settingsAppearanceSection),
          Text(l10n.settingsThemeModeLabel, style: theme.textTheme.titleSmall),
          const SizedBox(height: 6),
          _ChoiceWrap<ThemeMode>(
            selected: themeMode,
            onSelected: _setThemeMode,
            options: <_ChoiceOption<ThemeMode>>[
              _ChoiceOption<ThemeMode>(ThemeMode.system, l10n.themeModeSystem),
              _ChoiceOption<ThemeMode>(ThemeMode.light, l10n.themeModeLight),
              _ChoiceOption<ThemeMode>(ThemeMode.dark, l10n.themeModeDark),
            ],
          ),
          const SizedBox(height: 14),
          Text(l10n.settingsAccentLabel, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final AppAccent accent in AppAccent.values)
                _AccentChoice(
                  accent: accent,
                  selected: accent == currentAccent,
                  onTap: () => _setAccent(accent),
                ),
            ],
          ),
          const Divider(height: 32),

          buildReminderSection(),

          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.shield_outlined),
            title: Text(l10n.settingsTrust),
            subtitle: Text(l10n.settingsTrustSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (BuildContext _) => const TrustInfoScreen()),
            ),
          ),
          const Divider(height: 24),

          _SectionTitle(l10n.settingsBackupPersonal),
          Text(l10n.settingsBackupPersonalNote, style: theme.textTheme.bodySmall?.copyWith(height: 1.35)),
          const SizedBox(height: 8),
          Text(
            backupReminder.lastBackupAt == null
                ? l10n.settingsBackupNever
                : (backupReminder.due
                      ? l10n.settingsBackupLastOverdue(
                          _formatBackupDate(context, backupReminder.lastBackupAt!.toLocal()),
                        )
                      : l10n.settingsBackupLast(
                          _formatBackupDate(context, backupReminder.lastBackupAt!.toLocal()),
                        )),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: backupReminder.due
                  ? theme.colorScheme.error
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              FilledButton.icon(
                onPressed: _backupPersonalWithPhotos,
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(l10n.settingsBackupPersonalWithPhotos),
              ),
              OutlinedButton.icon(
                onPressed: _backupPersonal,
                icon: const Icon(Icons.download_outlined),
                label: Text(l10n.settingsBackupPersonalJson),
              ),
            ],
          ),
          const Divider(height: 32),

          // Open Food Facts attribution (ODbL) — always present (S7).
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(Icons.info_outline, size: 20, color: theme.colorScheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.settingsOffTitle,
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(l10n.settingsOffBody, style: theme.textTheme.bodySmall?.copyWith(height: 1.35)),
                ],
              ),
            ),
          ),
          const Divider(height: 32),

          _SectionTitle(l10n.settingsAbout),
          Text(l10n.settingsVersion(kAppVersion), style: theme.textTheme.bodySmall),
          const SizedBox(height: 6),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.description_outlined),
            title: Text(l10n.settingsLicenses),
            subtitle: Text(l10n.settingsLicensesSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (BuildContext _) => const LicensesScreen()),
            ),
          ),
          ],
        ),
        ),
        ),
      ),
    );
  }
}

String _formatBackupDate(BuildContext context, DateTime local) =>
    MaterialLocalizations.of(context).formatCompactDate(local);

class _ChoiceOption<T> {
  const _ChoiceOption(this.value, this.label);

  final T value;
  final String label;
}

/// Wrapping pill choices instead of a fixed-width [SegmentedButton]: labels
/// keep whole words on narrow screens and at large font scales.
class _ChoiceWrap<T> extends StatelessWidget {
  const _ChoiceWrap({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<_ChoiceOption<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        for (final _ChoiceOption<T> option in options)
          ChoiceChip(
            label: Text(option.label),
            selected: option.value == selected,
            onSelected: (_) => onSelected(option.value),
          ),
      ],
    );
  }
}

class _AccentChoice extends StatelessWidget {
  const _AccentChoice({
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final AppAccent accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Brightness brightness = Theme.of(context).brightness;
    final Color swatch =
        ColorScheme.fromSeed(seedColor: accent.seed, brightness: brightness).primary;
    final String label = switch (accent) {
      AppAccent.forest => l10n.accentForest,
      AppAccent.ocean => l10n.accentOcean,
      AppAccent.plum => l10n.accentPlum,
      AppAccent.terracotta => l10n.accentTerracotta,
      AppAccent.graphite => l10n.accentGraphite,
    };
    return ChoiceChip(
      avatar: CircleAvatar(backgroundColor: swatch, radius: 9),
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}
