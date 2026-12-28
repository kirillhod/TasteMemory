import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/invite.dart';
import 'package:tastememory/core/sync_core/lan_sync.dart';
import 'package:tastememory/features/group/join_group_screen.dart';
import 'package:tastememory/features/group/join_pairing_screen.dart';
import 'package:tastememory/features/group/sync_now_screen.dart';
import 'package:tastememory/features/shell/home_tab.dart';

import '../../support/test_harness.dart';

LanSyncResult _result(LanPeer peer, {int products = 0, int verdicts = 0, int photos = 0}) =>
    LanSyncResult(
      peer: peer,
      productsAdded: products,
      productsUpdated: 0,
      verdictsAdded: verdicts,
      verdictsUpdated: 0,
      authorsAdded: 0,
      aliasesChanged: 0,
      groupMerged: false,
      photosReceived: photos,
    );

void main() {
  setUpAll(setUpTestHarness);

  testWidgets('join by QR: profile → D1 → manifest → pairing over LAN → done', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness alice = TestHarness();
    addTearDown(alice.close);
    await alice.onboard(name: 'Алиса', withFamily: true);
    final GroupManifest manifest = await alice.repo.createGroup(name: 'Семья');
    final Invite invite = Invite.fromManifest(manifest);

    final TestHarness bob = TestHarness();
    addTearDown(bob.close);
    await bob.onboard(name: 'Боб');
    final LanPeer alicePeer = LanPeer(
      authorId: (await alice.repo.myProfile())!.id,
      authorName: 'Алиса',
      host: '127.0.0.1',
      port: 4040,
    );
    bob.lan.peersList = <LanPeer>[alicePeer];
    bob.lan.onSync = (LanPeer peer) => _result(peer, products: 1, verdicts: 2, photos: 1);

    await tester.pumpWidget(wrapApp(bob, JoinGroupScreen(invite: invite)));
    await tester.pumpAndSettle();

    expect(find.text('Join group'), findsNWidgets(2));
    expect(find.text('Семья'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Join group'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Join group'));
    await tester.pumpAndSettle();
    // D1 consent is required before anything is stored.
    expect(find.text('What others will see'), findsOneWidget);
    expect(await bob.repo.readManifest(), isNull);
    await tester.tap(find.text('I understand that this data will be available to the group members'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();

    final GroupManifest joined = (await bob.repo.readManifest())!;
    expect(joined.groupId, manifest.groupId);
    expect(joined.key, manifest.key);
    expect(joined.memberById((await bob.repo.myProfile())!.id)!.role, MemberRole.editor);

    // Pairing screen shows the discovered peer and exchanges data.
    expect(find.text('Connect to group'), findsOneWidget);
    expect(find.text('Алиса'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Exchange'));
    await tester.pumpAndSettle();
    expect(find.text('Synchronization complete'), findsOneWidget);
    expect(find.textContaining('photos: 1'), findsOneWidget);
    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(JoinPairingScreen)),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await tester.pumpAndSettle();
    expect(container.read(homeTabProvider), HomeTab.group);

    await unmountApp(tester);
  });

  testWidgets('sync now: real LAN result and honest no-changes/error messages', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: true);
    await h.repo.createGroup(name: 'Семья');
    final LanPeer peer = const LanPeer(
      authorId: 'mom',
      authorName: 'Мама',
      host: '127.0.0.1',
      port: 4040,
    );
    h.lan.peersList = <LanPeer>[peer];
    h.lan.onSync = (LanPeer p) => _result(p, products: 1, verdicts: 2, photos: 0);

    await tester.pumpWidget(wrapApp(h, const SyncNowScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Sync'), findsOneWidget);
    expect(find.text('Мама'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Exchange'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Received from Мама: 1 products, 2 verdicts, 0 photos'), findsOneWidget);
    await drainSnackBars(tester);

    h.lan.onSync = (LanPeer p) => _result(p);
    await tester.tap(find.widgetWithText(FilledButton, 'Exchange'));
    await tester.pumpAndSettle();
    expect(find.text('Мама: everything is up to date — no changes'), findsOneWidget);
    await drainSnackBars(tester);

    h.lan.nextSyncError = const LanSyncException('boom');
    await tester.tap(find.widgetWithText(FilledButton, 'Exchange'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Synchronization error'), findsOneWidget);
    await drainSnackBars(tester);

    // Hotspot fallback: native bridge fake shows SSID/password and can stop.
    await tester.tap(find.text('Start hotspot'));
    await tester.pumpAndSettle();
    expect(find.text('TasteMemory hotspot'), findsOneWidget);
    expect(find.text('Network: TasteMemory-test'), findsOneWidget);
    expect(find.text('Password: 12345678'), findsOneWidget);
    expect(h.hotspot.startCalls, 1);
    await tester.tap(find.text('Stop'));
    await tester.pumpAndSettle();
    expect(h.hotspot.stopCalls, 1);
    expect(find.text('Start hotspot'), findsOneWidget);

    await unmountApp(tester);
  });
}
