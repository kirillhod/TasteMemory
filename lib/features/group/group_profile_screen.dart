import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/ui/app_error.dart';
import '../../core/ui/avatar_emoji_fields.dart';
import '../../core/ui/confirm_dialog.dart';
import '../../core/ui/data_state_view.dart';
import '../../core/ui/emoji_input.dart';
import '../../core/ui/readable_width.dart';
import '../../l10n/generated/app_localizations.dart';

/// Edit group profile: name, emoji fallback and optional photo avatar. Uses the
/// same unified avatar/emoji fields as the user profile.
class GroupProfileScreen extends ConsumerStatefulWidget {
  const GroupProfileScreen({super.key, required this.groupId});

  final String groupId;

  @override
  ConsumerState<GroupProfileScreen> createState() => _GroupProfileScreenState();
}

class _GroupProfileScreenState extends ConsumerState<GroupProfileScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _emoji = TextEditingController(text: kDefaultGroupEmoji);
  String? _avatar;
  String? _seededGroupId;
  bool _nameError = false;
  bool _busy = false;
  bool _allowPop = false;

  @override
  void dispose() {
    _name.dispose();
    _emoji.dispose();
    super.dispose();
  }

  void _seed(GroupManifest manifest) {
    if (_seededGroupId == manifest.groupId) {
      return;
    }
    _seededGroupId = manifest.groupId;
    _name.text = manifest.name;
    _emoji.text = manifest.emoji;
    _avatar = manifest.avatar;
  }

  bool _dirty(GroupManifest manifest) {
    final String emoji = normalizeEmoji(_emoji.text, fallback: kDefaultGroupEmoji);
    return _name.text.trim() != manifest.name.trim() ||
        emoji != normalizeEmoji(manifest.emoji, fallback: kDefaultGroupEmoji) ||
        _avatar != manifest.avatar;
  }

  Future<void> _save(GroupManifest manifest) async {
    if (_busy) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    if (_name.text.trim().isEmpty) {
      setState(() => _nameError = true);
      return;
    }
    setState(() {
      _nameError = false;
      _busy = true;
    });
    try {
      await ref.read(repositoryProvider).updateGroupProfile(
        name: _name.text,
        emoji: normalizeEmoji(_emoji.text, fallback: kDefaultGroupEmoji),
        avatar: _avatar,
        groupId: manifest.groupId,
      );
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.groupProfileSaved)));
      }
    } on Object catch (error) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, error))));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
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
    final AsyncValue<Map<String, String>> settingsAsync = ref.watch(settingsProvider);
    if (firstAsyncError(<AsyncValue<dynamic>>[settingsAsync]) != null ||
        isAsyncLoading(<AsyncValue<dynamic>>[settingsAsync])) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.groupProfileTitle)),
        body: DataStateView(
          loading: isAsyncLoading(<AsyncValue<dynamic>>[settingsAsync]),
          error: firstAsyncError(<AsyncValue<dynamic>>[settingsAsync]),
          onRetry: () => ref.invalidate(settingsProvider),
          child: const SizedBox.shrink(),
        ),
      );
    }
    final List<GroupManifest> groups = ref.watch(manifestsProvider);
    GroupManifest? manifest;
    for (final GroupManifest candidate in groups) {
      if (candidate.groupId == widget.groupId) {
        manifest = candidate;
        break;
      }
    }
    if (manifest == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.groupProfileTitle)),
        body: Center(child: Text(l10n.groupNotFound)),
      );
    }
    final GroupManifest group = manifest;
    _seed(group);
    final bool dirty = _dirty(group);
    return PopScope(
      canPop: _allowPop || !dirty,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) {
          unawaited(_confirmDiscard());
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.groupProfileTitle)),
        body: ReadableWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                TextField(
                  controller: _name,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l10n.settingsGroupNameLabel,
                    errorText: _nameError ? l10n.settingsGroupNameRequired : null,
                  ),
                  onChanged: (_) {
                    if (_nameError) {
                      setState(() => _nameError = false);
                    } else {
                      setState(() {});
                    }
                  },
                ),
                const SizedBox(height: 16),
                AvatarEmojiFields(
                  emojiController: _emoji,
                  avatar: _avatar,
                  onAvatarChanged: (String? value) => setState(() => _avatar = value),
                  onChanged: () => setState(() {}),
                  emojiLabel: l10n.groupEmojiLabel,
                  quickEmojis: kGroupQuickEmojis,
                  fallbackEmoji: kDefaultGroupEmoji,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.settingsGroupId(group.groupId),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.outline,
                    fontFamily: 'monospace',
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _busy || !dirty ? null : () => _save(group),
                  icon: const Icon(Icons.check),
                  label: Text(l10n.settingsSaveGroup),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
