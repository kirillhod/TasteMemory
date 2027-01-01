import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/sync_core/lan_sync.dart';
import '../../l10n/generated/app_localizations.dart';
import 'widgets/hotspot_section.dart';
import '../../core/ui/app_error.dart';

/// S6.4/S6.5 "Sync now": local devices of the group → exchange → honest result.
class SyncNowScreen extends ConsumerStatefulWidget {
  const SyncNowScreen({super.key});

  @override
  ConsumerState<SyncNowScreen> createState() => _SyncNowScreenState();
}

class _SyncNowScreenState extends ConsumerState<SyncNowScreen> {
  late final LanSyncService _lan;
  StreamSubscription<List<LanPeer>>? _peerSub;
  List<LanPeer> _peers = const <LanPeer>[];
  bool _starting = true;
  bool _syncing = false;
  bool _startedService = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _lan = ref.read(lanSyncProvider);
    _peers = _lan.currentPeers;
    _peerSub = _lan.peers.listen((List<LanPeer> peers) {
      if (mounted) {
        setState(() => _peers = peers);
      }
    });
    unawaited(_start());
  }

  @override
  void dispose() {
    unawaited(_peerSub?.cancel());
    if (_startedService) {
      unawaited(_lan.stop());
    }
    super.dispose();
  }

  Future<void> _start() async {
    if (mounted) {
      setState(() {
        _starting = true;
        _error = null;
      });
    }
    try {
      if (_lan.isRunning) {
        await _lan.refreshDiscovery();
      } else {
        _startedService = true;
        await _lan.start();
      }
      if (mounted) {
        setState(() {
          _starting = false;
          _peers = _lan.currentPeers;
          _error = _lan.discoveryError;
        });
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _starting = false;
          _error = error;
        });
      }
    }
  }

  Future<void> _refresh() async {
    if (mounted) {
      setState(() {
        _starting = true;
        _error = null;
      });
    }
    try {
      await _lan.refreshDiscovery();
      if (mounted) {
        setState(() {
          _starting = false;
          _peers = _lan.currentPeers;
          _error = _lan.discoveryError;
        });
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _starting = false;
          _error = error;
        });
      }
    }
  }

  Future<void> _sync(LanPeer peer) async {
    if (_syncing) {
      return;
    }
    setState(() => _syncing = true);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      final LanSyncResult result = await _lan.syncWith(peer);
      if (!mounted) {
        return;
      }
      setState(() => _syncing = false);
      final int products = result.productsAdded + result.productsUpdated;
      final int verdicts = result.verdictsAdded + result.verdictsUpdated;
      final String message = result.hasChanges || result.photosReceived > 0 || result.groupMerged
          ? l10n.syncPeerChanged(peer.authorName, products, verdicts, result.photosReceived)
          : l10n.syncPeerNoChanges(peer.authorName);
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } on LanSyncUnreachableException {
      if (!mounted) {
        return;
      }
      setState(() => _syncing = false);
      messenger.showSnackBar(SnackBar(content: Text(l10n.syncPeerUnreachable(peer.authorName))));
      unawaited(_refresh());
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _syncing = false);
      messenger.showSnackBar(SnackBar(content: Text(l10n.syncFailed(appErrorMessage(l10n, error)))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.syncTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          if (_starting || _syncing) ...<Widget>[
            Row(
              children: <Widget>[
                const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(_syncing ? l10n.syncExchanging : l10n.joinPairingWaiting),
                ),
              ],
            ),
          ] else if (_peers.isEmpty) ...<Widget>[
            Text(l10n.syncNoPeers, style: theme.textTheme.bodyMedium),
          ] else ...<Widget>[
            Text(l10n.syncFoundTitle, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            for (final LanPeer peer in _peers)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.phone_android),
                  title: Text(peer.authorName),
                  trailing: FilledButton(
                    onPressed: _syncing ? null : () => unawaited(_sync(peer)),
                    child: Text(l10n.syncPeerAction),
                  ),
                ),
              ),
          ],
          if (_error != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              l10n.syncLanUnavailable,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
            ),
          ],
          const SizedBox(height: 8),
          Text(l10n.syncBothOpenHint, style: theme.textTheme.bodySmall),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _starting || _syncing ? null : () => unawaited(_refresh()),
            icon: const Icon(Icons.refresh),
            label: Text(l10n.syncRefreshAction),
          ),
          const SizedBox(height: 12),
          Text(l10n.syncHotspotHint, style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          const HotspotSection(),
        ],
      ),
    );
  }
}
