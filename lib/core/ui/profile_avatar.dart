import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import 'emoji_input.dart';

/// Decodes an avatar data URI (`data:image/...;base64,...`) into bytes.
/// Returns `null` when there is no avatar or it is not a valid data URI.
Uint8List? decodeAvatarBytes(String? avatar) {
  if (avatar == null || avatar.isEmpty || !isValidAvatarDataUri(avatar)) {
    return null;
  }
  final int comma = avatar.indexOf(',');
  if (comma < 0 || comma == avatar.length - 1) {
    return null;
  }
  try {
    return base64Decode(avatar.substring(comma + 1));
  } on Object {
    return null;
  }
}

/// Round avatar: a custom photo when [avatar] is set and decodable, otherwise
/// the [emoji] on a colored circle.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.emoji,
    this.avatar,
    this.size = 40,
    this.backgroundColor,
  });

  final String emoji;
  final String? avatar;
  final double size;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Uint8List? bytes = decodeAvatarBytes(avatar);
    return ClipOval(
      child: Container(
        width: size,
        height: size,
        color: backgroundColor ?? scheme.primaryContainer,
        alignment: Alignment.center,
        child: bytes != null
            ? Image.memory(
                bytes,
                width: size,
                height: size,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (BuildContext _, Object _, StackTrace? _) => _emoji(scheme),
              )
            : _emoji(scheme),
      ),
    );
  }

  Widget _emoji(ColorScheme scheme) {
    return Text(
      normalizeEmoji(emoji),
      style: TextStyle(fontSize: size * 0.5, color: scheme.onPrimaryContainer),
    );
  }
}
