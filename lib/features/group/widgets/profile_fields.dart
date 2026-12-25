import 'package:material_ui/material_ui.dart';

import '../../../core/ui/avatar_picker.dart';
import '../../../l10n/generated/app_localizations.dart';

const List<String> _quickEmojis = <String>[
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
    final ThemeData theme = Theme.of(context);
    final String emoji = emojiController.text.trim().isEmpty ? '🙂' : emojiController.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TextField(
          controller: nameController,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: l10n.createGroupProfileLabel,
            border: const OutlineInputBorder(),
            errorText: showNameError && nameController.text.trim().isEmpty
                ? l10n.createGroupNameRequired
                : null,
          ),
          onChanged: (_) => onChanged(),
        ),
        const SizedBox(height: 16),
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
                onChanged: (_) => onChanged(),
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
