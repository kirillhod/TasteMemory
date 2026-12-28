import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import 'avatar_picker.dart';
import 'emoji_input.dart';

/// Unified avatar + name + emoji editor used by the user profile (settings and
/// create/join group screens) and the group profile. Compact by default: one
/// avatar row (photo picker, optional remove icon) and one row with the name
/// and emoji fields side by side.
class AvatarEmojiFields extends StatelessWidget {
  const AvatarEmojiFields({
    super.key,
    required this.emojiController,
    required this.avatar,
    required this.onAvatarChanged,
    required this.onChanged,
    this.nameController,
    this.nameLabel,
    this.nameErrorText,
    this.nameTextCapitalization = TextCapitalization.words,
    this.onNameChanged,
    this.emojiLabel,
    this.fallbackEmoji = kDefaultEmoji,
    this.showNote = false,
    this.showAvatar = true,
    this.size = 56,
  });

  final TextEditingController emojiController;
  final String? avatar;
  final ValueChanged<String?> onAvatarChanged;
  final VoidCallback onChanged;
  final TextEditingController? nameController;
  final String? nameLabel;
  final String? nameErrorText;
  final TextCapitalization nameTextCapitalization;
  final VoidCallback? onNameChanged;
  final String? emojiLabel;
  final String fallbackEmoji;
  final bool showNote;
  final bool showAvatar;
  final double size;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final String emoji = emojiController.text.trim().isEmpty
        ? fallbackEmoji
        : normalizeEmoji(emojiController.text, fallback: fallbackEmoji);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (showAvatar) ...<Widget>[
          AvatarPicker(
            emoji: emoji,
            avatar: avatar,
            onChanged: onAvatarChanged,
            size: size,
          ),
          if (showNote) ...<Widget>[
            const SizedBox(height: 4),
            Text(l10n.avatarNote, style: theme.textTheme.bodySmall?.copyWith(height: 1.35)),
          ],
          const SizedBox(height: 12),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (nameController != null) ...<Widget>[
              Expanded(
                child: TextField(
                  controller: nameController,
                  textCapitalization: nameTextCapitalization,
                  onChanged: (_) => onNameChanged?.call(),
                  decoration: InputDecoration(
                    labelText: nameLabel,
                    errorText: nameErrorText,
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            SizedBox(
              width: 132,
              child: TextField(
                controller: emojiController,
                inputFormatters: const <TextInputFormatter>[
                  SingleEmojiInputFormatter(),
                ],
                onChanged: (_) => onChanged(),
                decoration: InputDecoration(
                  labelText: emojiLabel ?? l10n.settingsEmojiLabel,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
