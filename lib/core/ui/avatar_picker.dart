import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../files/photo_picker.dart';
import '../providers.dart';
import 'photo_source_sheet.dart';
import 'profile_avatar.dart';

/// Avatar preview with "pick from gallery / take a photo" and "remove photo".
/// The emoji stays as the fallback (and the visible avatar when no photo is set).
class AvatarPicker extends ConsumerWidget {
  const AvatarPicker({
    super.key,
    required this.emoji,
    required this.avatar,
    required this.onChanged,
    this.size = 64,
  });

  final String emoji;
  final String? avatar;
  final ValueChanged<String?> onChanged;
  final double size;

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final PhotoSource? source = await showPhotoSourceSheet(context);
    if (source == null || !context.mounted) {
      return;
    }
    try {
      final String? picked = await ref.read(photoPickerProvider).pickAvatar(source: source);
      if (picked != null && context.mounted) {
        onChanged(picked);
      }
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.avatarPickFailed)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        ProfileAvatar(emoji: emoji, avatar: avatar, size: size),
        const SizedBox(width: 14),
        Expanded(
          child: Wrap(
            spacing: 4,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                onPressed: () => _pick(context, ref),
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(avatar == null ? l10n.avatarPick : l10n.avatarChange),
              ),
              if (avatar != null)
                IconButton(
                  tooltip: l10n.avatarRemove,
                  onPressed: () => onChanged(null),
                  icon: const Icon(Icons.delete_outline),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
