import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/ui/app_error.dart';
import '../../core/ui/avatar_emoji_fields.dart';
import '../../core/ui/confirm_dialog.dart';
import '../../core/ui/emoji_input.dart';
import '../../core/ui/readable_width.dart';
import '../../l10n/generated/app_localizations.dart';
import 'about_settings_screen.dart';
import 'appearance_settings_screen.dart';
import 'backup_settings_screen.dart';
import 'reminders_settings_screen.dart';
import 'settings_widgets.dart';

/// S7 settings home: profile + group (inline with dirty-state Save), plus
/// links to focused sub-pages (Appearance, Reminders, Backup, About).
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _emoji = TextEditingController();
  final TextEditingController _groupName = TextEditingController();
  final TextEditingController _groupEmoji = TextEditingController(text: kDefaultGroupEmoji);
  String? _avatar;
  String? _groupAvatar;
  String? _seededGroupId;
  bool _groupError = false;
  bool _groupBusy = false;
  bool _seeded = false;
  bool _busy = false;
  bool _allowPop = false;

  @override
  void dispose() {
    _name.dispose();
    _emoji.dispose();
    _groupName.dispose();
    _groupEmoji.dispose();
    super.dispose();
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

  void _open(Widget screen) {
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (BuildContext _) => screen),
      ),
    );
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
    final bool profileDirty = _profileDirty(me);
    final bool groupDirty = _groupDirty(manifest);
    final bool hasUnsaved = profileDirty || groupDirty;
    final bool canWriteGroup = ref.watch(canWriteGroupProvider);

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
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SettingsSectionTitle(l10n.settingsProfileSection),
                AvatarEmojiFields(
                  nameController: _name,
                  nameLabel: l10n.settingsNameLabel,
                  onNameChanged: () => setState(() {}),
                  emojiController: _emoji,
                  emojiLabel: l10n.settingsEmojiLabel,
                  avatar: _avatar,
                  onAvatarChanged: (String? value) => setState(() => _avatar = value),
                  onChanged: () => setState(() {}),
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

                SettingsSectionTitle(l10n.settingsGroupSection),
                if (manifest == null)
                  Text(l10n.settingsGroupEmpty, style: theme.textTheme.bodySmall)
                else if (!canWriteGroup) ...<Widget>[
                  Text(
                    '${manifest.emoji} ${manifest.name}',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.settingsGroupId(manifest.groupId),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.outline,
                      fontFamily: 'monospace',
                    ),
                  ),
                ] else ...<Widget>[
                  AvatarEmojiFields(
                    nameController: _groupName,
                    nameLabel: l10n.settingsGroupNameLabel,
                    nameErrorText: _groupError ? l10n.settingsGroupNameRequired : null,
                    nameTextCapitalization: TextCapitalization.sentences,
                    onNameChanged: () {
                      if (_groupError) {
                        setState(() => _groupError = false);
                      } else {
                        setState(() {});
                      }
                    },
                    emojiController: _groupEmoji,
                    emojiLabel: l10n.groupEmojiLabel,
                    avatar: _groupAvatar,
                    onAvatarChanged: (String? value) => setState(() => _groupAvatar = value),
                    onChanged: () => setState(() {}),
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

                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.palette_outlined),
                  title: Text(l10n.settingsAppearanceSection),
                  subtitle: Text(l10n.settingsAppearanceTileSubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _open(const AppearanceSettingsScreen()),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.notifications_outlined),
                  title: Text(l10n.settingsRemindersSection),
                  subtitle: Text(l10n.settingsRemindersTileSubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _open(const RemindersSettingsScreen()),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.backup_outlined),
                  title: Text(l10n.settingsBackupTileTitle),
                  subtitle: Text(l10n.settingsBackupTileSubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _open(const BackupSettingsScreen()),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.info_outline),
                  title: Text(l10n.settingsAbout),
                  subtitle: Text(l10n.settingsAboutTileSubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _open(const AboutSettingsScreen()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
