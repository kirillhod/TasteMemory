import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/sync_core/lan_sync.dart';
import '../../core/ui/profile_avatar.dart';
import '../../l10n/generated/app_localizations.dart';
import '../shell/home_tab.dart';
import 'import_flow.dart';
import 'widgets/lan_sync_panel.dart';

/// S6.3 pairing after QR join: find the group's device on the local network
/// and exchange author bundles, with file import as a fallback.
class JoinPairingScreen extends ConsumerWidget {
  const JoinPairingScreen({super.key, required this.manifest});

  final GroupManifest manifest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.joinPairingTitle)),
      body: LanSyncPanel(
        noPeersText: l10n.joinPairingNoPeers,
        header: Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    ProfileAvatar(
                      emoji: manifest.emoji,
                      avatar: manifest.avatar,
                      size: 36,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        manifest.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.joinPairingIntro(manifest.name),
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
        footerBuilder: (bool syncing) => OutlinedButton.icon(
          onPressed: syncing ? null : () => startImportFlow(context, ref),
          icon: const Icon(Icons.file_open_outlined),
          label: Text(l10n.joinPairingFileAction),
        ),
        onSynced: (
          BuildContext context,
          LanPeer peer,
          LanSyncResult result,
        ) async {
          final AppLocalizations l10n = AppLocalizations.of(context);
          final bool changed =
              result.hasChanges ||
              result.photosReceived > 0 ||
              result.groupMerged;
          await showDialog<void>(
            context: context,
            barrierDismissible: false,
            builder: (BuildContext ctx) => AlertDialog(
              title: Text(l10n.syncDoneTitle),
              content: Text(
                changed
                    ? l10n.syncDoneBody(
                        result.productsAdded + result.productsUpdated,
                        result.verdictsAdded + result.verdictsUpdated,
                        result.photosReceived,
                        result.authorsAdded,
                      )
                    : l10n.syncDoneNoChanges,
              ),
              actions: <Widget>[
                FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(l10n.importOk),
                ),
              ],
            ),
          );
          if (!context.mounted) {
            return;
          }
          ref.read(homeTabProvider.notifier).select(HomeTab.group);
          Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
        },
      ),
    );
  }
}
