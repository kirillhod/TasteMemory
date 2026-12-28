import 'package:material_ui/material_ui.dart';

import '../../../core/ui/avatar_emoji_fields.dart';
import '../../../l10n/generated/app_localizations.dart';

/// Shared profile name + avatar + emoji fields for the create/join group screens.
class GroupProfileFields extends StatelessWidget {
  const GroupProfileFields({
    super.key,
    required this.nameController,
    required this.emojiController,
    required this.avatar,
    required this.showNameError,
    required this.onAvatarChanged,
    required this.onChanged,
    this.showAvatar = true,
  });

  final TextEditingController nameController;
  final TextEditingController emojiController;
  final String? avatar;
  final bool showNameError;
  final ValueChanged<String?> onAvatarChanged;
  final VoidCallback onChanged;
  final bool showAvatar;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AvatarEmojiFields(
      nameController: nameController,
      nameLabel: l10n.createGroupProfileLabel,
      nameErrorText: showNameError && nameController.text.trim().isEmpty
          ? l10n.createGroupNameRequired
          : null,
      onNameChanged: onChanged,
      emojiController: emojiController,
      emojiLabel: l10n.createGroupEmojiLabel,
      avatar: avatar,
      onAvatarChanged: onAvatarChanged,
      onChanged: onChanged,
      showNote: true,
      showAvatar: showAvatar,
    );
  }
}
