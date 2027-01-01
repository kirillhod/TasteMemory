import 'package:material_ui/material_ui.dart';

import '../../core/sync_core/lan_sync.dart';
import '../../l10n/generated/app_localizations.dart';
import 'widgets/lan_sync_panel.dart';

/// S6.4/S6.5 "Sync now": local devices of the group → exchange → honest result.
class SyncNowScreen extends StatelessWidget {
  const SyncNowScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.syncTitle)),
      body: LanSyncPanel(
        noPeersText: l10n.syncNoPeers,
        onSynced: (BuildContext context, LanPeer peer, LanSyncResult result) async {
          final AppLocalizations l10n = AppLocalizations.of(context);
          final int products = result.productsAdded + result.productsUpdated;
          final int verdicts = result.verdictsAdded + result.verdictsUpdated;
          final String message =
              result.hasChanges ||
                  result.photosReceived > 0 ||
                  result.groupMerged
              ? l10n.syncPeerChanged(
                  peer.authorName,
                  products,
                  verdicts,
                  result.photosReceived,
                )
              : l10n.syncPeerNoChanges(peer.authorName);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(message)));
        },
      ),
    );
  }
}
