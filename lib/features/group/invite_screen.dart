import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/models/models.dart';
import '../../core/sync_core/invite.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/profile_avatar.dart';
import '../../l10n/generated/app_localizations.dart';
import 'group_export.dart';

/// S6.2: big QR invite (group id + open key) with a file fallback.
class InviteScreen extends ConsumerWidget {
  const InviteScreen({super.key, required this.manifest});

  final GroupManifest manifest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final String payload = Invite.fromManifest(manifest).toWebUri().toString();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.inviteTitle)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                    ),
                    child: QrImageView(
                      data: payload,
                      version: QrVersions.auto,
                      size: 240,
                      backgroundColor: Colors.white,
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: Colors.black,
                      ),
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    ProfileAvatar(
                      emoji: manifest.emoji,
                      avatar: manifest.avatar,
                      size: 40,
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        manifest.name,
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.inviteBody,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => shareInviteFlow(context, ref, manifest),
                  icon: const Icon(Icons.share_outlined),
                  label: Text(l10n.inviteShare),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: payload));
                    if (!context.mounted) {
                      return;
                    }
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(content: Text(l10n.inviteLinkCopied)));
                  },
                  icon: const Icon(Icons.copy_outlined),
                  label: Text(l10n.inviteCopyLink),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => exportInviteFlow(context, ref, manifest),
                  icon: const Icon(Icons.save_alt),
                  label: Text(l10n.inviteSaveFile),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
