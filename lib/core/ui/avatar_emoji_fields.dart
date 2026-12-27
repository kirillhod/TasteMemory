import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import 'avatar_picker.dart';
import 'emoji_input.dart';

/// Unified avatar + emoji editor used by the user profile (settings and
/// create/join group screens) and the group profile, so both look and behave
/// the same: optional photo avatar, emoji fallback, and a compact emoji field.
class AvatarEmojiFields extends StatelessWidget {
  const AvatarEmojiFields({
    super.key,
    required this.emojiController,
    required this.avatar,
    required this.onAvatarChanged,
    required this.onChanged,
    this.emojiLabel,
    this.fallbackEmoji = kDefaultEmoji,
  });

  final TextEditingController emojiController;
  final String? avatar;
  final ValueChanged<String?> onAvatarChanged;
  final VoidCallback onChanged;
  final String? emojiLabel;
  final String fallbackEmoji;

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
        Text(l10n.avatarLabel, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        AvatarPicker(
          emoji: emoji,
          avatar: avatar,
          onChanged: onAvatarChanged,
        ),
        const SizedBox(height: 4),
        Text(l10n.avatarNote, style: theme.textTheme.bodySmall?.copyWith(height: 1.35)),
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: 120,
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
        ),
      ],
    );
  }
}
