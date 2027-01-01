import 'package:material_ui/material_ui.dart';

import '../../../core/data/tastememory_repository.dart';
import '../../../core/models/models.dart';
import '../../../core/ui/avatar_emoji_fields.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../../../core/ui/emoji_input.dart';
import '../../../l10n/generated/app_localizations.dart';

/// Shared draft/validation/save state for editing a group profile, used both
/// inline in Settings and on the dedicated [GroupProfileScreen].
class GroupProfileEditorController extends ChangeNotifier {
  final TextEditingController name = TextEditingController();
  final TextEditingController emoji = TextEditingController(
    text: kDefaultGroupEmoji,
  );
  String? _avatar;
  String? _seededGroupId;
  bool _nameError = false;
  bool _busy = false;
  bool _allowPop = false;

  String? get avatar => _avatar;
  bool get nameError => _nameError;
  bool get busy => _busy;
  bool get allowPop => _allowPop;

  @override
  void dispose() {
    name.dispose();
    emoji.dispose();
    super.dispose();
  }

  /// Seeds the fields from [manifest] once per group id, so incoming sync
  /// updates never overwrite an in-progress edit of the same group.
  void seed(GroupManifest manifest) {
    if (_seededGroupId == manifest.groupId) {
      return;
    }
    _seededGroupId = manifest.groupId;
    name.text = manifest.name;
    emoji.text = manifest.emoji;
    _avatar = manifest.avatar;
    _nameError = false;
  }

  bool isDirty(GroupManifest? manifest) {
    if (manifest == null) {
      return false;
    }
    final String currentEmoji = normalizeEmoji(
      emoji.text,
      fallback: kDefaultGroupEmoji,
    );
    return name.text.trim() != manifest.name.trim() ||
        currentEmoji !=
            normalizeEmoji(manifest.emoji, fallback: kDefaultGroupEmoji) ||
        _avatar != manifest.avatar;
  }

  void onNameChanged() {
    if (_nameError) {
      _nameError = false;
    }
    notifyListeners();
  }

  void onFieldsChanged() => notifyListeners();

  void setAvatar(String? value) {
    _avatar = value;
    notifyListeners();
  }

  /// Persists the group profile and reports the result through [showMessage].
  Future<bool> save({
    required TasteMemoryRepository repo,
    required GroupManifest manifest,
    required String successMessage,
    required void Function(String message) showMessage,
    required String Function(Object error) errorMessage,
  }) async {
    if (_busy) {
      return false;
    }
    if (name.text.trim().isEmpty) {
      _nameError = true;
      notifyListeners();
      return false;
    }
    _nameError = false;
    _busy = true;
    notifyListeners();
    try {
      await repo.updateGroupProfile(
        name: name.text,
        emoji: normalizeEmoji(emoji.text, fallback: kDefaultGroupEmoji),
        avatar: _avatar,
        groupId: manifest.groupId,
      );
      showMessage(successMessage);
      return true;
    } on Object catch (error) {
      showMessage(errorMessage(error));
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> confirmDiscard({
    required BuildContext context,
    required AppLocalizations l10n,
  }) async {
    final bool discard = await showConfirmDialog(
      context,
      title: l10n.settingsUnsavedTitle,
      body: l10n.settingsUnsavedBody,
      confirmLabel: l10n.cardUnsavedNoteDiscard,
      cancelLabel: l10n.cardUnsavedNoteStay,
    );
    if (!discard || !context.mounted) {
      return;
    }
    _allowPop = true;
    notifyListeners();
    Navigator.of(context).pop();
  }
}

/// Group profile fields shared by Settings and the dedicated profile screen.
class GroupProfileFields extends StatelessWidget {
  const GroupProfileFields({
    super.key,
    required this.controller,
    required this.groupId,
    this.showNote = false,
  });

  final GroupProfileEditorController controller;
  final String groupId;
  final bool showNote;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AvatarEmojiFields(
          nameController: controller.name,
          nameLabel: l10n.settingsGroupNameLabel,
          nameErrorText: controller.nameError
              ? l10n.settingsGroupNameRequired
              : null,
          nameTextCapitalization: TextCapitalization.sentences,
          onNameChanged: controller.onNameChanged,
          emojiController: controller.emoji,
          emojiLabel: l10n.groupEmojiLabel,
          fallbackEmoji: kDefaultGroupEmoji,
          avatar: controller.avatar,
          onAvatarChanged: controller.setAvatar,
          onChanged: controller.onFieldsChanged,
          showNote: showNote,
        ),
        const SizedBox(height: 8),
        GroupProfileIdLabel(groupId: groupId),
      ],
    );
  }
}

/// Read-only summary shown when the current profile may not edit the group.
class GroupProfileSummary extends StatelessWidget {
  const GroupProfileSummary({super.key, required this.manifest});

  final GroupManifest manifest;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          '${manifest.emoji} ${manifest.name}',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        GroupProfileIdLabel(groupId: manifest.groupId),
      ],
    );
  }
}

class GroupProfileIdLabel extends StatelessWidget {
  const GroupProfileIdLabel({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return Text(
      l10n.settingsGroupId(groupId),
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.outline,
        fontFamily: 'monospace',
      ),
    );
  }
}
