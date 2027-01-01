import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/ui/app_error.dart';
import '../../core/ui/avatar_emoji_fields.dart';
import '../../core/ui/emoji_input.dart';
import '../../core/ui/readable_width.dart';
import '../../l10n/generated/app_localizations.dart';
import '../group/widgets/group_profile_editor.dart';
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
  final GroupProfileEditorController _groupEditor =
      GroupProfileEditorController();
  String? _avatar;
  bool _seeded = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _groupEditor.addListener(_onGroupChanged);
  }

  @override
  void dispose() {
    _name.dispose();
    _emoji.dispose();
    _groupEditor
      ..removeListener(_onGroupChanged)
      ..dispose();
    super.dispose();
  }

  void _onGroupChanged() {
    if (mounted) {
      setState(() {});
    }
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

  Future<void> _saveGroup(GroupManifest manifest) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    await _groupEditor.save(
      repo: ref.read(repositoryProvider),
      manifest: manifest,
      successMessage: l10n.settingsGroupSaved,
      showMessage: _snack,
      errorMessage: (Object error) => appErrorMessage(l10n, error),
    );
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

  Future<void> _confirmDiscard() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    await _groupEditor.confirmDiscard(context: context, l10n: l10n);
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
    if (manifest != null) {
      _groupEditor.seed(manifest);
    }
    if (!_seeded && me != null) {
      _seeded = true;
      _name.text = me.name;
      _emoji.text = normalizeEmoji(me.emoji);
      _avatar = me.avatar;
    }
    final bool profileDirty = _profileDirty(me);
    final bool groupDirty = _groupEditor.isDirty(manifest);
    final bool hasUnsaved = profileDirty || groupDirty;
    final bool canWriteGroup = ref.watch(canWriteGroupProvider);

    return PopScope(
      canPop: _groupEditor.allowPop || !hasUnsaved,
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
                  GroupProfileSummary(manifest: manifest),
                ] else ...<Widget>[
                  GroupProfileFields(
                    controller: _groupEditor,
                    groupId: manifest.groupId,
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.tonal(
                      onPressed: _groupEditor.busy || !groupDirty
                          ? null
                          : () => _saveGroup(manifest),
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
