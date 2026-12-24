import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/tastememory_repository.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/ui/avatar_picker.dart';
import '../../l10n/generated/app_localizations.dart';
import 'invite_screen.dart';
import 'widgets/d1_dialog.dart';

const List<String> _quickEmojis = <String>['🙂', '😀', '👨', '👩', '🧑', '👵', '👴', '🧒', '🐱', '🍀'];

/// S6.1: group name + my profile → D1 consent → manifest stored locally → QR.
class CreateFamilyScreen extends ConsumerStatefulWidget {
  const CreateFamilyScreen({super.key});

  @override
  ConsumerState<CreateFamilyScreen> createState() => _CreateFamilyScreenState();
}

class _CreateFamilyScreenState extends ConsumerState<CreateFamilyScreen> {
  late final TextEditingController _groupName;
  late final TextEditingController _profileName;
  late final TextEditingController _emoji;
  String? _avatar;
  bool _avatarChanged = false;
  bool _seeded = false;
  bool _error = false;
  bool _busy = false;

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
    _profileName = TextEditingController(text: me?.name ?? 'Я');
    _emoji = TextEditingController(text: me?.emoji ?? '🙂');
    _avatar = me?.avatar;
  }

  @override
  void dispose() {
    _groupName.dispose();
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
    final String profileName = _profileName.text.trim();
    final String emoji = _emoji.text.trim().isEmpty ? '🙂' : _emoji.text.trim();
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
      if (_avatarChanged) {
        await repo.updateProfile(name: profileName, emoji: emoji, avatar: _avatar);
      } else {
        await repo.updateProfile(name: profileName, emoji: emoji);
      }
      final GroupManifest manifest = await repo.createGroup(name: groupName, createNew: true);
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
      messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailed(error.toString()))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.createGroupTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          TextField(
            controller: _groupName,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.createGroupNameLabel,
              border: const OutlineInputBorder(),
              errorText: _error && _groupName.text.trim().isEmpty ? l10n.createGroupNameRequired : null,
            ),
            onChanged: (_) {
              if (_error) {
                setState(() {});
              }
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _profileName,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: l10n.createGroupProfileLabel,
              border: const OutlineInputBorder(),
              errorText: _error && _profileName.text.trim().isEmpty ? l10n.createGroupNameRequired : null,
            ),
            onChanged: (_) {
              if (_error) {
                setState(() {});
              }
            },
          ),
          const SizedBox(height: 16),
          Text(l10n.avatarLabel, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          AvatarPicker(
            emoji: _emoji.text.trim().isEmpty ? '🙂' : _emoji.text.trim(),
            avatar: _avatar,
            onChanged: (String? value) => setState(() {
              _avatar = value;
              _avatarChanged = true;
            }),
          ),
          const SizedBox(height: 4),
          Text(l10n.avatarNote, style: theme.textTheme.bodySmall?.copyWith(height: 1.35)),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(
                width: 96,
                child: TextField(
                  controller: _emoji,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: l10n.createGroupEmojiLabel,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: <Widget>[
                    for (final String candidate in _quickEmojis)
                      ChoiceChip(
                        label: Text(candidate, style: const TextStyle(fontSize: 18)),
                        selected: _emoji.text.trim() == candidate,
                        onSelected: (_) => setState(() => _emoji.text = candidate),
                        showCheckmark: false,
                      ),
                  ],
                ),
              ),
            ],
          ),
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
