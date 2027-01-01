import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/tastememory_repository.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/sync_core/invite.dart';
import '../../l10n/generated/app_localizations.dart';
import 'join_pairing_screen.dart';
import 'widgets/d1_dialog.dart';
import 'widgets/profile_fields.dart';
import '../../core/ui/app_error.dart';

/// S6.3 join: scanned QR invite → confirm my profile → D1 consent → pairing.
class JoinGroupScreen extends ConsumerStatefulWidget {
  const JoinGroupScreen({super.key, required this.invite});

  final Invite invite;

  @override
  ConsumerState<JoinGroupScreen> createState() => _JoinGroupScreenState();
}

class _JoinGroupScreenState extends ConsumerState<JoinGroupScreen> {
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
    final AuthorProfile? me = ref.read(myProfileProvider);
    _profileName = TextEditingController(
      text: me?.name ?? AppLocalizations.of(context).defaultProfileName,
    );
    _emoji = TextEditingController(text: me?.emoji ?? '🙂');
    _avatar = me?.avatar;
  }

  @override
  void dispose() {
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
    final String profileName = _profileName.text.trim();
    final String emoji = _emoji.text.trim().isEmpty ? '🙂' : _emoji.text.trim();
    if (profileName.isEmpty) {
      setState(() => _error = true);
      return;
    }
    setState(() => _error = false);

    final TasteMemoryRepository repo = ref.read(repositoryProvider);

    // D1 is shown to the joiner too, with an explicit confirmation.
    final bool? confirmed = await showD1Dialog(context);
    if (confirmed != true || !mounted) {
      return;
    }
    setState(() => _busy = true);
    try {
      if (_avatarChanged) {
        await repo.updateProfile(name: profileName, emoji: emoji, avatar: _avatar);
      } else {
        await repo.updateProfile(name: profileName, emoji: emoji);
      }
      final GroupManifest manifest = await repo.joinGroup(
        widget.invite,
        fallbackName: l10n.createGroupNameDefault,
      );
      if (!mounted) {
        return;
      }
      await navigator.pushReplacement(
        MaterialPageRoute<void>(
          builder: (BuildContext _) =>
              JoinPairingScreen(manifest: manifest),
        ),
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

    return Scaffold(
      appBar: AppBar(title: Text(l10n.joinGroupTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(l10n.groupInviteTitle, style: theme.textTheme.labelLarge),
                  const SizedBox(height: 4),
                  Text(
                    widget.invite.groupName.trim().isEmpty
                        ? l10n.createGroupNameDefault
                        : widget.invite.groupName,
                    style: theme.textTheme.titleLarge,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          GroupProfileFields(
            nameController: _profileName,
            emojiController: _emoji,
            avatar: _avatar,
            showNameError: _error,
            onAvatarChanged: (String? value) => setState(() {
              _avatar = value;
              _avatarChanged = true;
            }),
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _busy ? null : _submit,
            icon: const Icon(Icons.group_add_outlined),
            label: Text(l10n.joinGroupSubmit),
          ),
          const SizedBox(height: 12),
          Text(l10n.d1Body.split('\n\n').first, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
