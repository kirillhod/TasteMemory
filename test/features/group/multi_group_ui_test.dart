import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/providers.dart';
import 'package:tastememory/features/catalog/domain/catalog_view.dart';
import 'package:tastememory/features/catalog/presentation/catalog_page.dart';
import 'package:tastememory/features/verdict/presentation/product_card_screen.dart';

import '../../support/test_harness.dart';

class _OpenCardHost extends StatelessWidget {
  const _OpenCardHost(this.productRef);

  final String productRef;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Builder(
        builder: (BuildContext ctx) => Center(
          child: FilledButton(
            onPressed: () => Navigator.of(ctx).push(
              MaterialPageRoute<void>(
                builder: (BuildContext _) => ProductCardScreen(productRef: productRef),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
  }
}

void main() {
  setUpAll(setUpTestHarness);

  testWidgets('header context switcher selects personal and any local group', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: true);
    final GroupManifest family = await h.repo.createGroup(name: 'Семья');
    await h.repo.createGroup(name: 'Друзья', createNew: true);

    await tester.pumpWidget(wrapApp(h, const CatalogPage()));
    await settleDatabase(tester);

    expect(find.text('Друзья'), findsOneWidget);
    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(CatalogPage)),
    );
    await tester.tap(find.text('Друзья'));
    await tester.pumpAndSettle();
    expect(find.text('Куда писать вердикты?'), findsOneWidget);
    expect(find.text('Семья'), findsOneWidget);
    expect(find.text('Личное'), findsWidgets);

    await tester.tap(find.text('Семья').last);
    await tester.pumpAndSettle();
    expect(container.read(activeGroupIdProvider), family.groupId);
    expect(container.read(activeSpaceProvider), Space.group);
    expect(find.text('Семья'), findsOneWidget);

    await tester.tap(find.text('Семья'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Личное').last);
    await tester.pumpAndSettle();
    expect(container.read(activeSpaceProvider), Space.personal);
    expect(find.text('Личное'), findsWidgets);

    await unmountApp(tester);
  });

  testWidgets('a new group catalog does not inherit products or opinions from another group (ADR-056)', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: true);
    await h.repo.createGroup(name: 'Семья');
    final Product yogurt = await h.repo.quickAddProduct(gtin14: '04605825007430', name: 'Йогурт');
    await h.repo.putVerdict(
      productRef: yogurt.ref,
      space: Space.group,
      value: VerdictValue.buy,
      note: 'мой',
    );
    await seedFamilyOpinion(
      h,
      productRef: yogurt.ref,
      productName: 'Йогурт',
      value: VerdictValue.never,
      note: 'маме не зашло',
      receivedAgo: const Duration(hours: 2),
    );
    final GroupManifest friends = await h.repo.createGroup(name: 'Друзья', createNew: true);

    await tester.pumpWidget(wrapApp(h, const CatalogPage()));
    await settleDatabase(tester);

    // The new group starts empty: the old group's product, my verdict and the
    // old family aggregate must not leak into its catalog.
    expect(find.text('Друзья'), findsOneWidget);
    expect(find.text('Йогурт'), findsNothing);
    expect(find.text('Пока пусто'), findsOneWidget);
    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(CatalogPage)),
    );
    expect(container.read(activeGroupIdProvider), friends.groupId);
    expect(container.read(catalogRowsProvider), isEmpty);

    // Switching to the old group still shows the product with its opinions.
    await tester.tap(find.text('Друзья'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Семья').last);
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Семья'), findsOneWidget);
    expect(find.text('Йогурт'), findsOneWidget);
    expect(container.read(catalogRowsProvider).single.myValue, VerdictValue.buy);
    expect(container.read(catalogRowsProvider).single.familyCount(VerdictValue.never), 1);
    await unmountApp(tester);
  });

  testWidgets('a group created from another group shows my copied verdicts and no foreign opinions (ADR-057)', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: true);
    final GroupManifest family = await h.repo.createGroup(name: 'Семья');
    final Product mine = await h.repo.quickAddProduct(gtin14: '04605825007430', name: 'Йогурт');
    final Product momsOnly = await h.repo.quickAddProduct(gtin14: '04610003252786', name: 'Кефир');
    await h.repo.putVerdict(
      productRef: mine.ref,
      space: Space.group,
      value: VerdictValue.buy,
      note: 'моё',
    );
    await seedFamilyOpinion(
      h,
      productRef: mine.ref,
      productName: 'Йогурт',
      value: VerdictValue.never,
      note: 'мамино',
    );
    await seedFamilyOpinion(
      h,
      productRef: momsOnly.ref,
      productName: 'Кефир',
      authorId: 'dad',
      authorName: 'Папа',
      value: VerdictValue.buy,
    );
    final GroupManifest friends = await h.repo.createGroup(
      name: 'Друзья',
      createNew: true,
      sourceGroupId: family.groupId,
    );
    expect(friends.groupId, isNot(family.groupId));

    await tester.pumpWidget(wrapApp(h, const CatalogPage()));
    await settleDatabase(tester);
    expect(find.text('Йогурт'), findsOneWidget);
    expect(find.text('Кефир'), findsNothing);
    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(CatalogPage)),
    );
    final CatalogRow row = container.read(catalogRowsProvider).single;
    expect(row.product.ref, mine.ref);
    expect(row.myValue, VerdictValue.buy);
    expect(row.myNote, 'моё');
    expect(row.familyCounts, isEmpty);
    await unmountApp(tester);
  });

  testWidgets('product card shows target context and shares card + my verdict to another group', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: true);
    await h.repo.createGroup(name: 'Семья');
    final GroupManifest friends = await h.repo.createGroup(name: 'Друзья', createNew: true);
    final Product p = await h.repo.createManualProduct(name: 'Лимонад');
    await h.repo.putVerdict(
      productRef: p.ref,
      space: Space.group,
      value: VerdictValue.buy,
      note: 'вкусный',
    );

    await tester.pumpWidget(wrapApp(h, ProductCardScreen(productRef: p.ref)));
    await settleDatabase(tester);

    expect(find.text('Пишу в: Друзья'), findsOneWidget);
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    expect(find.text('Поделиться карточкой…'), findsOneWidget);
    await tester.tap(find.text('Поделиться карточкой…'));
    await tester.pumpAndSettle();
    expect(find.text('Куда поделиться карточкой?'), findsOneWidget);
    await tester.tap(find.text('Семья').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('скопированы в «Семья»'), findsOneWidget);

    final GroupManifest family = (await h.repo.readManifests())
        .firstWhere((GroupManifest m) => m.name == 'Семья');
    final List<Verdict> familyVerdicts = (await tester.runAsync(
      () => h.repo.watchVerdictsFor(space: Space.group, groupId: family.groupId).first,
    ))!;
    expect(familyVerdicts.single.value, VerdictValue.buy);
    expect(familyVerdicts.single.note, 'вкусный');
    expect(friends.groupId, isNot(family.groupId));
    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('unrated personal card shares to a group; share sheet lists only other contexts', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: true);
    final GroupManifest family = await h.repo.createGroup(name: 'Семья');
    await h.repo.setActiveSpace(Space.personal);
    final Product p = await h.repo.createManualProduct(name: 'Домашний');

    await tester.pumpWidget(wrapApp(h, ProductCardScreen(productRef: p.ref)));
    await settleDatabase(tester);

    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    expect(find.text('Поделиться карточкой…'), findsOneWidget);
    await tester.tap(find.text('Поделиться карточкой…'));
    await tester.pumpAndSettle();
    expect(find.text('Куда поделиться карточкой?'), findsOneWidget);
    expect(find.text('Личное'), findsNothing);
    expect(find.text('Семья'), findsOneWidget);
    await tester.tap(find.text('Семья'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Карточка скопирована в «Семья»'), findsOneWidget);

    final Map<String, Set<({Space space, String groupId})>> origins =
        (await tester.runAsync(() => h.repo.watchProductOrigins().first))!;
    expect(
      origins[p.ref],
      containsAll(<({Space space, String groupId})>[
        (space: Space.personal, groupId: ''),
        (space: Space.group, groupId: family.groupId),
      ]),
    );
    final List<Verdict> verdicts =
        (await tester.runAsync(() => h.repo.watchVerdicts().first))!;
    expect(verdicts, isEmpty);
    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('group card with my verdict shares card + verdict to Personal', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: true);
    final GroupManifest family = await h.repo.createGroup(name: 'Семья');
    final Product p = await h.repo.createManualProduct(name: 'Лимонад');
    await h.repo.putVerdict(
      productRef: p.ref,
      space: Space.group,
      value: VerdictValue.buy,
      note: 'вкусный',
    );

    await tester.pumpWidget(wrapApp(h, ProductCardScreen(productRef: p.ref)));
    await settleDatabase(tester);

    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Поделиться карточкой…'));
    await tester.pumpAndSettle();
    expect(find.text('Личное'), findsOneWidget);
    expect(find.text('Семья'), findsNothing);
    await tester.tap(find.text('Личное'));
    await tester.pumpAndSettle();
    expect(find.textContaining('скопированы в «Личное»'), findsOneWidget);

    final List<Verdict> personal = (await tester.runAsync(
      () => h.repo.watchVerdictsFor(space: Space.personal).first,
    ))!;
    expect(personal.single.value, VerdictValue.buy);
    expect(personal.single.note, 'вкусный');
    final List<Verdict> group = (await tester.runAsync(
      () => h.repo.watchVerdictsFor(space: Space.group, groupId: family.groupId).first,
    ))!;
    expect(group.single.value, VerdictValue.buy);
    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('read-only group card hides edit, disables add-to-list, still shares out to Personal', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: true);
    await h.repo.createGroup(name: 'Семья');
    final Product p = await h.repo.createManualProduct(name: 'Йогурт');
    await h.repo.putVerdict(
      productRef: p.ref,
      space: Space.group,
      value: VerdictValue.buy,
    );
    await h.repo.leaveGroup();
    await h.repo.setActiveSpace(Space.group);

    await tester.pumpWidget(wrapApp(h, ProductCardScreen(productRef: p.ref)));
    await settleDatabase(tester);

    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    final IconButton addToList = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.playlist_add),
    );
    expect(addToList.onPressed, isNull);
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Поделиться карточкой…'));
    await tester.pumpAndSettle();
    expect(find.text('Личное'), findsOneWidget);
    await tester.tap(find.text('Личное'));
    await tester.pumpAndSettle();
    expect(find.textContaining('скопированы в «Личное»'), findsOneWidget);

    final List<Verdict> personal = (await tester.runAsync(
      () => h.repo.watchVerdictsFor(space: Space.personal).first,
    ))!;
    expect(personal.single.value, VerdictValue.buy);
    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('unsaved note guard: stay, discard, or save before leaving the card', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product p = await h.repo.quickAddProduct(gtin14: '04605825007430', name: 'Йогурт');
    await h.repo.putVerdict(
      productRef: p.ref,
      space: Space.personal,
      value: VerdictValue.buy,
      note: 'старая',
    );

    await tester.pumpWidget(wrapApp(h, _OpenCardHost(p.ref)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await settleDatabase(tester);

    await tester.enterText(find.byType(TextField), 'новая заметка');
    await tester.pump();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Несохранённая заметка'), findsOneWidget);

    // Stay keeps the card and the typed text.
    await tester.tap(find.text('Остаться'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductCardScreen), findsOneWidget);

    // Discard leaves without changing the stored note.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Не сохранять'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductCardScreen), findsNothing);
    expect((await repoVerdicts(tester, h)).single.note, 'старая');

    // Reopen, edit and save from the guard dialog.
    await tester.tap(find.text('open'));
    await settleDatabase(tester);
    await tester.enterText(find.byType(TextField), 'сохранённая');
    await tester.pump();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Сохранить заметку'));
    await settleDatabase(tester);
    expect(find.byType(ProductCardScreen), findsNothing);
    expect((await repoVerdicts(tester, h)).single.note, 'сохранённая');
    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('product card closes without unsaved dialog when note is unchanged', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product p = await h.repo.quickAddProduct(gtin14: '04605825007430', name: 'Йогурт');
    await h.repo.putVerdict(
      productRef: p.ref,
      space: Space.personal,
      value: VerdictValue.buy,
      note: 'старая',
    );

    await tester.pumpWidget(wrapApp(h, _OpenCardHost(p.ref)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await settleDatabase(tester);
    expect(find.byType(ProductCardScreen), findsOneWidget);
    expect(find.text('старая'), findsOneWidget);

    // Simply viewing the card and going back must not ask to save a note.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Несохранённая заметка'), findsNothing);
    expect(find.byType(ProductCardScreen), findsNothing);
    await drainSnackBars(tester);
    await unmountApp(tester);
  });
}
