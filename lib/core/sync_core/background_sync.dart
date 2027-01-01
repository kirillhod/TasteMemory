import 'dart:async';
import 'dart:io';
import 'dart:ui' show DartPluginRegistrant;

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:workmanager/workmanager.dart';

import '../data/tastememory_repository.dart';
import '../db/app_database.dart';
import 'lan_sync.dart';

/// Periodic background LAN sync task (SPEC §7: workmanager, 15 min floor).
const String kBackgroundSyncUniqueName = 'tastememory.periodicLanSync';
const String kBackgroundSyncTaskName = 'lanSync';

class BackgroundSyncCoordinator {
  bool _initialized = false;
  bool? _scheduled;
  bool _updating = false;
  bool _pending = false;
  bool _pendingValue = false;

  Future<void> update(bool hasGroup) async {
    if (_updating) {
      _pending = true;
      _pendingValue = hasGroup;
      return;
    }
    _updating = true;
    try {
      await _apply(hasGroup);
      while (_pending) {
        _pending = false;
        await _apply(_pendingValue);
      }
    } finally {
      _updating = false;
    }
  }

  Future<void> _apply(bool hasGroup) async {
    if (!Platform.isAndroid) {
      return;
    }
    try {
      if (!_initialized) {
        await Workmanager().initialize(backgroundSyncDispatcher);
        _initialized = true;
      }
      if (hasGroup == _scheduled) {
        return;
      }
      if (hasGroup) {
        await Workmanager().registerPeriodicTask(
          kBackgroundSyncUniqueName,
          kBackgroundSyncTaskName,
          frequency: const Duration(minutes: 15),
          initialDelay: const Duration(minutes: 15),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
        );
        _scheduled = true;
      } else {
        await Workmanager().cancelByUniqueName(kBackgroundSyncUniqueName);
        _scheduled = false;
      }
    } on Object {
      // Background scheduling is best-effort; foreground sync still works.
    }
  }
}

/// Entry point invoked by Workmanager in a background isolate.
@pragma('vm:entry-point')
void backgroundSyncDispatcher() {
  Workmanager().executeTask((String task, Map<String, dynamic>? inputData) async {
    if (task != kBackgroundSyncTaskName) {
      return true;
    }
    try {
      DartPluginRegistrant.ensureInitialized();
      final Directory docs = await getApplicationDocumentsDirectory();
      final AppDatabase db = AppDatabase(
        openAppDatabaseFile(File(p.join(docs.path, 'tastememory.sqlite'))),
      );
      try {
        final TasteMemoryRepository repo = TasteMemoryRepository(
          db,
          docsDirectory: () async => docs,
        );
        if (await repo.activeSyncGroupId() != null) {
          await runBackgroundLanSync(repo);
        }
      } finally {
        await db.close();
      }
    } on Object {
      // Background sync never crashes the app/worker.
    }
    return true;
  });
}

/// Opens the LAN node for a short window, exchanges with discovered peers of
/// the same group and stops. Exposed for tests/diagnostics.
Future<int> runBackgroundLanSync(
  TasteMemoryRepository repo, {
  Duration discoverWindow = const Duration(seconds: 8),
}) async {
  // A distinct mDNS name avoids colliding with a foreground node of this device.
  final LanSyncNode node = LanSyncNode(repo: repo, instanceSuffix: '-bg');
  final Map<String, LanPeer> peers = <String, LanPeer>{};
  final StreamSubscription<List<LanPeer>> sub = node.peers.listen((List<LanPeer> list) {
    for (final LanPeer peer in list) {
      peers[peer.authorId] = peer;
    }
  });
  int synced = 0;
  try {
    await node.start();
    final DateTime deadline = DateTime.now().add(discoverWindow);
    // Collect every peer for the whole discovery window; stopping at the first
    // peer would skip the rest of the group until the next 15-minute run.
    while (DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
  } on Object {
    // Discovery/network unavailable: nothing to do in background.
  } finally {
    await sub.cancel();
  }
  for (final LanPeer peer in peers.values.toList()) {
    try {
      await node.syncWith(peer);
      synced++;
    } on Object {
      // Try the other peers; a failed peer must not abort the task.
    }
  }
  await node.dispose();
  return synced;
}
