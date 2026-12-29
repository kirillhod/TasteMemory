import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/tastememory_repository.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/ui/app_error.dart';
import '../../core/ui/avatar_emoji_fields.dart';
import '../../core/ui/emoji_input.dart';
import '../../l10n/generated/app_localizations.dart';
import 'invite_screen.dart';
import 'widgets/d1_dialog.dart';
import 'widgets/profile_fields.dart';

/// S6.1: group profile (name, emoji, avatar) + my member profile → D1 consent
/// → manifest stored locally → QR.
class CreateGroupScreen extends ConsumerStatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  ConsumerState<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends ConsumerState<CreateGroupScreen> {
  late final TextEditingController _groupName;
  late final TextEditingController _groupEmoji;
  String? _groupAvatar;
  late final TextEditingController _profileName;
  late final TextEditingController _emoji;
  bool _seeded = false;
  bool _error = false;
  bool _busy = false;
  String? _sourceGroupId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seeded) {
      return;
    }
    _seeded = true;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthorProfile? me = ref.read(myProfileProvider);
    _groupName = TextEditingController(text: l10n.createGroupNameDefault);
    _groupEmoji = TextEditingController(text: kDefaultGroupEmoji);
    _profileName = TextEditingController(text: me?.name ?? l10n.defaultProfileName);
    _emoji = TextEditingController(text: me?.emoji ?? '🙂');
  }

  @override
  void dispose() {
    _groupName.dispose();
    _groupEmoji.dispose();
    _profileName.dispose();
    _emoji.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    final String groupName = _groupName.text.trim();
    final String groupEmoji = normalizeEmoji(_groupEmoji.text, fallback: kDefaultGroupEmoji);
    final String profileName = _profileName.text.trim();
    final String emoji = normalizeEmoji(_emoji.text);
    if (groupName.isEmpty || profileName.isEmpty) {
      setState(() => _error = true);
      return;
    }
    setState(() => _error = false);

    // D1 is shown to the creator too, with an explicit confirmation.
    final bool? confirmed = await showD1Dialog(context);
    if (confirmed != true || !mounted) {
      return;
    }
    setState(() => _busy = true);
    try {
      final TasteMemoryRepository repo = ref.read(repositoryProvider);
      await repo.updateProfile(name: profileName, emoji: emoji);
      final GroupManifest manifest = await repo.createGroup(
        name: groupName,
        createNew: true,
        sourceGroupId: _sourceGroupId,
        emoji: groupEmoji,
        avatar: _groupAvatar,
      );
      if (!mounted) {
        return;
      }
      await navigator.pushReplacement(
        MaterialPageRoute<void>(builder: (BuildContext _) => InviteScreen(manifest: manifest)),
      );
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _busy = false);
      messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailed(appErrorMessage(l10n, error)))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final List<GroupManifest> groups = ref.watch(manifestsProvider);
    // Keep the selected source valid if that group was removed meanwhile.
    final String? selectedSource =
        groups.any((GroupManifest g) => g.groupId == _sourceGroupId) ? _sourceGroupId : null;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.createGroupTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          // Group identity: avatar, name and emoji fallback of the new group.
          AvatarEmojiFields(
            nameController: _groupName,
            nameLabel: l10n.createGroupNameLabel,
            nameErrorText:
                _error && _groupName.text.trim().isEmpty ? l10n.createGroupNameRequired : null,
            nameTextCapitalization: TextCapitalization.sentences,
            onNameChanged: () {
              if (_error) {
                setState(() {});
              }
            },
            emojiController: _groupEmoji,
            emojiLabel: l10n.groupEmojiLabel,
            fallbackEmoji: kDefaultGroupEmoji,
            avatar: _groupAvatar,
            onAvatarChanged: (String? value) => setState(() => _groupAvatar = value),
            onChanged: () => setState(() {}),
            showNote: true,
          ),
          const SizedBox(height: 16),
          // My member profile in the group (name + emoji only; the avatar is
          // the personal profile photo and is edited in Settings).
          GroupProfileFields(
            nameController: _profileName,
            emojiController: _emoji,
            avatar: null,
            showAvatar: false,
            showNameError: _error,
            onAvatarChanged: (_) {},
            onChanged: () => setState(() {}),
          ),
          if (groups.isNotEmpty) ...<Widget>[
            const SizedBox(height: 20),
            Text(l10n.createGroupBaseTitle, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                ChoiceChip(
                  label: Text(l10n.createGroupBaseEmpty),
                  selected: selectedSource == null,
                  onSelected: (_) => setState(() => _sourceGroupId = null),
                ),
                for (final GroupManifest group in groups)
                  ChoiceChip(
                    label: Text(l10n.createGroupBaseFromGroup(group.name)),
                    selected: selectedSource == group.groupId,
                    onSelected: (_) => setState(() => _sourceGroupId = group.groupId),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(l10n.createGroupBaseNote, style: theme.textTheme.bodySmall),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _busy ? null : _submit,
            icon: const Icon(Icons.lock_outline),
            label: Text(l10n.createGroupSubmit),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.d1Body.split('\n\n').first,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
