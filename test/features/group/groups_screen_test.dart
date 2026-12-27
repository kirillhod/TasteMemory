import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/providers.dart';
import 'package:tastememory/features/catalog/presentation/catalog_page.dart';
import 'package:tastememory/features/group/groups_screen.dart';
import 'package:tastememory/features/verdict/presentation/product_card_screen.dart';

import '../../support/test_harness.dart';

void main() {
  setUpAll(setUpTestHarness);

  testWidgets('groups screen lists all local groups and selects the active context', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: true);
    final GroupManifest family = await h.repo.createGroup(name: 'Семья');
    await h.repo.createGroup(name: 'Друзья', createNew: true);

    await tester.pumpWidget(wrapApp(h, const GroupsScreen()));
    await settleDatabase(tester);

    expect(find.text('Группы'), findsOneWidget);
    expect(find.text('Семья'), findsOneWidget);
    expect(find.text('Друзья'), findsOneWidget);
    expect(find.text('активна'), findsOneWidget);
    expect(find.textContaining('Участники: 1'), findsNWidgets(2));

    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(GroupsScreen)),
    );
    await tester.tap(find.text('Семья'));
    await settleDatabase(tester);
    expect(container.read(activeGroupIdProvider), family.groupId);
    expect(container.read(activeSpaceProvider), Space.group);
    expect(find.text('активна'), findsOneWidget);

    await unmountApp(tester);
  });

  testWidgets('groups screen renames, leaves/rejoins and removes a group', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: true);
    final GroupManifest family = await h.repo.createGroup(name: 'Семья');
    final GroupManifest friends = await h.repo.createGroup(name: 'Друзья', createNew: true);

    await tester.pumpWidget(wrapApp(h, const GroupsScreen()));
    await settleDatabase(tester);

    Finder menuFor(String name) => find.descendant(
      of: find.widgetWithText(Card, name),
      matching: find.byIcon(Icons.more_vert),
    );

    // Edit the first group profile (name, emoji and avatar live in one screen).
    await tester.tap(menuFor('Семья'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Изменить группу'));
    await tester.pumpAndSettle();
    expect(find.text('Профиль группы'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Семья 2');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Сохранить группу'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect((await h.repo.readManifest(groupId: family.groupId))!.name, 'Семья 2');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Семья 2'), findsOneWidget);
    await drainSnackBars(tester);

    // Leave the group: badge appears; rejoin clears it.
    await tester.tap(menuFor('Семья 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Выйти из группы'));
    await tester.pumpAndSettle();
    expect(find.text('Выйти из группы?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Выйти'));
    await tester.pumpAndSettle();
    expect(find.text('вышел'), findsOneWidget);
    await drainSnackBars(tester);

    await tester.tap(menuFor('Семья 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Вернуться в группу'));
    await tester.pumpAndSettle();
    expect(find.text('вышел'), findsNothing);
    await drainSnackBars(tester);

    // Leave again, then remove the local copy from the device.
    await tester.tap(menuFor('Семья 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Выйти из группы'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Выйти'));
    await tester.pumpAndSettle();
    await drainSnackBars(tester);

    await tester.tap(menuFor('Семья 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Убрать с устройства'));
    await tester.pumpAndSettle();
    expect(find.text('Убрать группу с устройства?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Убрать с устройства'));
    await tester.pumpAndSettle();

    expect(find.text('Семья 2'), findsNothing);
    final List<GroupManifest> remaining = await h.repo.readManifests();
    expect(remaining.single.groupId, friends.groupId);
    expect((await h.repo.readManifest())!.groupId, friends.groupId);
    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('context switcher opens the groups management screen', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: true);
    await h.repo.createGroup(name: 'Семья');

    await tester.pumpWidget(wrapApp(h, const CatalogPage()));
    await settleDatabase(tester);

    await tester.tap(find.text('Семья'));
    await tester.pumpAndSettle();
    expect(find.text('Управление группами'), findsOneWidget);
    await tester.tap(find.text('Управление группами'));
    await tester.pumpAndSettle();
    expect(find.byType(GroupsScreen), findsOneWidget);
    expect(find.text('Группы'), findsOneWidget);

    await unmountApp(tester);
  });

  testWidgets('freshness is per group: an old opinion in one group stays stale in it but not in another', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: true);
    final GroupManifest family = await h.repo.createGroup(name: 'Семья');
    final Product p = await h.repo.quickAddProduct(gtin14: '04605825007430', name: 'Йогурт');
    await h.repo.putVerdict(
      productRef: p.ref,
      space: Space.group,
      value: VerdictValue.buy,
    );
    await seedFamilyOpinion(
      h,
      productRef: p.ref,
      productName: 'Йогурт',
      note: 'старое',
      receivedAgo: const Duration(hours: 25),
    );

    await h.repo.createGroup(name: 'Друзья', createNew: true);
    await h.repo.putVerdict(
      productRef: p.ref,
      space: Space.group,
      value: VerdictValue.buy,
    );
    await seedFamilyOpinion(
      h,
      productRef: p.ref,
      productName: 'Йогурт',
      note: 'свежее',
      receivedAgo: const Duration(hours: 2),
    );

    await tester.pumpWidget(wrapApp(h, ProductCardScreen(productRef: p.ref)));
    await settleDatabase(tester);
    expect(find.text('«свежее»'), findsOneWidget);
    expect(find.textContaining('получены больше 24 часов назад'), findsNothing);

    // Switch the active group to the family: only its timestamp applies.
    await h.repo.setActiveGroup(family.groupId);
    await settleDatabase(tester);
    await tester.pumpAndSettle();
    expect(find.text('«старое»'), findsOneWidget);
    expect(find.textContaining('больше 24 часов назад'), findsOneWidget);

    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('LAN node follows the active group context and stops in Personal', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: true);
    final GroupManifest family = await h.repo.createGroup(name: 'Семья');
    await h.repo.createGroup(name: 'Друзья', createNew: true);
    final GlobalKey probe = GlobalKey();

    await tester.pumpWidget(
      wrapApp(
        h,
        Consumer(
          builder: (BuildContext context, WidgetRef ref, Widget? child) {
            ref.watch(lanSyncCoordinatorProvider);
            return SizedBox(key: probe);
          },
        ),
      ),
    );
    await settleDatabase(tester);
    expect(h.lan.isRunning, isTrue);
    expect(h.lan.startCalls, 1);

    final ProviderContainer container = ProviderScope.containerOf(tester.element(find.byKey(probe)));

    // Switch active group: LAN node restarts for the new group.
    await h.repo.setActiveGroup(family.groupId);
    await settleDatabase(tester);
    expect(h.lan.isRunning, isTrue);
    expect(h.lan.startCalls, 2);

    // Personal context: LAN node stops.
    container.read(spaceSelectionProvider.notifier).select(Space.personal);
    await settleDatabase(tester);
    expect(h.lan.isRunning, isFalse);
    final int stops = h.lan.stopCalls;

    // Back to Group context: node starts again for the active group.
    container.read(spaceSelectionProvider.notifier).select(Space.group);
    await settleDatabase(tester);
    expect(h.lan.isRunning, isTrue);
    expect(h.lan.startCalls, greaterThanOrEqualTo(3));
    expect(h.lan.stopCalls, greaterThan(stops));

    await unmountApp(tester);
  });
}
