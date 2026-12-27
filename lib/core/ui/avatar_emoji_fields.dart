import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import 'avatar_picker.dart';
import 'emoji_input.dart';

/// Suggested emojis for a user profile.
const List<String> kPersonQuickEmojis = <String>[
  '🙂',
  '😀',
  '👨',
  '👩',
  '🧑',
  '👵',
  '👴',
  '🧒',
  '🐱',
  '🍀',
];

/// Suggested emojis for a group profile.
const List<String> kGroupQuickEmojis = <String>[
  '👥',
  '👨',
  '👩',
  '🧑',
  '🧒',
  '👵',
  '👴',
  '🏠',
  '🎉',
  '🍀',
];

/// Unified avatar + emoji editor used by the user profile (settings and
/// create/join group screens) and the group profile, so both look and behave
/// the same: optional photo avatar, emoji fallback, quick emoji chips.
class AvatarEmojiFields extends StatelessWidget {
  const AvatarEmojiFields({
    super.key,
    required this.emojiController,
    required this.avatar,
    required this.onAvatarChanged,
    required this.onChanged,
    this.emojiLabel,
    this.quickEmojis = kPersonQuickEmojis,
    this.fallbackEmoji = kDefaultEmoji,
  });

  final TextEditingController emojiController;
  final String? avatar;
  final ValueChanged<String?> onAvatarChanged;
  final VoidCallback onChanged;
  final String? emojiLabel;
  final List<String> quickEmojis;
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
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: 96,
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
            const SizedBox(width: 12),
            Expanded(
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: <Widget>[
                  for (final String candidate in quickEmojis)
                    ChoiceChip(
                      label: Text(candidate, style: const TextStyle(fontSize: 18)),
                      selected: emojiController.text.trim() == candidate,
                      onSelected: (_) {
                        emojiController.text = candidate;
                        onChanged();
                      },
                      showCheckmark: false,
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
