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
      pushed: true,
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

    expect(find.text('Вход в группу'), findsOneWidget);
    expect(find.text('Семья'), findsOneWidget);
    expect(find.text('Войти в группу'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Войти в группу'));
    await tester.pumpAndSettle();
    // D1 consent is required before anything is stored.
    expect(find.text('Что увидят другие'), findsOneWidget);
    expect(await bob.repo.readManifest(), isNull);
    await tester.tap(find.text('Я понимаю, что эти данные станут доступны участникам группы'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Продолжить'));
    await tester.pumpAndSettle();

    final GroupManifest joined = (await bob.repo.readManifest())!;
    expect(joined.groupId, manifest.groupId);
    expect(joined.key, manifest.key);
    expect(joined.memberById((await bob.repo.myProfile())!.id)!.role, MemberRole.editor);

    // Pairing screen shows the discovered peer and exchanges data.
    expect(find.text('Подключение к группе'), findsOneWidget);
    expect(find.text('Алиса'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Обменяться'));
    await tester.pumpAndSettle();
    expect(find.text('Синхронизация завершена'), findsOneWidget);
    expect(find.textContaining('фото: 1'), findsOneWidget);
    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(JoinPairingScreen)),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Готово'));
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
    expect(find.text('Синхронизация'), findsOneWidget);
    expect(find.text('Мама'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Обменяться'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Изменения с Мама: товаров 1, вердиктов 2, фото 0'), findsOneWidget);
    await drainSnackBars(tester);

    h.lan.onSync = (LanPeer p) => _result(p);
    await tester.tap(find.widgetWithText(FilledButton, 'Обменяться'));
    await tester.pumpAndSettle();
    expect(find.text('С Мама: всё уже актуально — изменений нет'), findsOneWidget);
    await drainSnackBars(tester);

    h.lan.nextSyncError = const LanSyncException('boom');
    await tester.tap(find.widgetWithText(FilledButton, 'Обменяться'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Не удалось синхронизироваться'), findsOneWidget);
    await drainSnackBars(tester);

    // Hotspot fallback: native bridge fake shows SSID/password and can stop.
    await tester.tap(find.text('Включить точку доступа'));
    await tester.pumpAndSettle();
    expect(find.text('Точка доступа TasteMemory'), findsOneWidget);
    expect(find.text('Сеть: TasteMemory-test'), findsOneWidget);
    expect(find.text('Пароль: 12345678'), findsOneWidget);
    expect(h.hotspot.startCalls, 1);
    await tester.tap(find.text('Остановить'));
    await tester.pumpAndSettle();
    expect(h.hotspot.stopCalls, 1);
    expect(find.text('Включить точку доступа'), findsOneWidget);

    await unmountApp(tester);
  });
}
