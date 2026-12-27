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
  });

  final TextEditingController nameController;
  final TextEditingController emojiController;
  final String? avatar;
  final bool showNameError;
  final ValueChanged<String?> onAvatarChanged;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TextField(
          controller: nameController,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: l10n.createGroupProfileLabel,
            errorText: showNameError && nameController.text.trim().isEmpty
                ? l10n.createGroupNameRequired
                : null,
          ),
          onChanged: (_) => onChanged(),
        ),
        const SizedBox(height: 16),
        AvatarEmojiFields(
          emojiController: emojiController,
          avatar: avatar,
          onAvatarChanged: onAvatarChanged,
          onChanged: onChanged,
          emojiLabel: l10n.createGroupEmojiLabel,
        ),
      ],
    );
  }
}
