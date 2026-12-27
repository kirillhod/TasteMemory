import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/features/catalog/presentation/catalog_page.dart';
import 'package:tastememory/features/shell/home_tab.dart';
import 'package:tastememory/features/shopping/presentation/shopping_list_screen.dart';
import 'package:tastememory/features/try_queue/try_queue_page.dart';
import 'package:tastememory/features/verdict/presentation/product_card_screen.dart';

import '../support/test_harness.dart';

void main() {
  setUpTestHarness();

  testWidgets('theme gives standard buttons and icon buttons 48dp targets', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    await tester.pumpWidget(
      wrapApp(
        h,
        Scaffold(
          body: Column(
            children: <Widget>[
              FilledButton(onPressed: () {}, child: const Text('filled')),
              OutlinedButton(onPressed: () {}, child: const Text('outlined')),
              TextButton(onPressed: () {}, child: const Text('text')),
              IconButton(onPressed: () {}, icon: const Icon(Icons.add)),
            ],
          ),
        ),
      ),
    );
    for (final Type type in <Type>[FilledButton, OutlinedButton, TextButton, IconButton]) {
      expect(tester.getSize(find.byType(type)).height, greaterThanOrEqualTo(48), reason: '$type');
    }
    await unmountApp(tester);
  });

  testWidgets('empty catalog offers a Scan CTA that switches to the Scan tab', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    await tester.pumpWidget(wrapApp(h, const CatalogPage()));
    await settleDatabase(tester);

    expect(find.text('Пока пусто'), findsOneWidget);
    expect(find.text('Сканировать товар'), findsOneWidget);
    await tester.tap(find.text('Сканировать товар'));
    await tester.pump();
    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(CatalogPage)),
    );
    expect(container.read(homeTabProvider), HomeTab.scan);
    await unmountApp(tester);
  });

  testWidgets('shopping +/- buttons are 48dp, labelled and fit 200% text', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final SemanticsHandle semantics = tester.ensureSemantics();

    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product p = await h.repo.createManualProduct(name: 'Bananas');
    final ShoppingList list = await h.repo.createShoppingList(name: 'Shop');
    await h.repo.addShoppingItem(listId: list.id, productRef: p.ref, qtyNeeded: 2, unit: 'kg');

    await tester.pumpWidget(wrapApp(h, ShoppingListScreen(listId: list.id)));
    await settleDatabase(tester);

    final Finder minusButton = find.ancestor(
      of: find.byIcon(Icons.remove_circle_outline),
      matching: find.byType(IconButton),
    );
    final Finder plusButton = find.ancestor(
      of: find.byIcon(Icons.add_circle_outline),
      matching: find.byType(IconButton),
    );
    expect(tester.getSize(minusButton).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(minusButton).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(plusButton).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(plusButton).height, greaterThanOrEqualTo(48));
    expect(find.byTooltip('Уменьшить количество'), findsOneWidget);
    expect(find.byTooltip('Увеличить количество'), findsOneWidget);
    expect(tester.getSemantics(minusButton).getSemanticsData().tooltip, 'Уменьшить количество');
    expect(tester.getSemantics(plusButton).getSemanticsData().tooltip, 'Увеличить количество');
    expect(tester.takeException(), isNull);

    semantics.dispose();
    await unmountApp(tester);
  });

  testWidgets('product star buttons are 48dp and labelled', (WidgetTester tester) async {
    useTallViewport(tester);
    final SemanticsHandle semantics = tester.ensureSemantics();

    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    await seedPersonalVerdict(
      h,
      gtin: '04605825007430',
      name: 'Milk',
      value: VerdictValue.buy,
      stars: 3,
    );

    await tester.pumpWidget(wrapApp(h, const ProductCardScreen(productRef: '04605825007430')));
    await settleDatabase(tester);
    await tester.ensureVisible(find.byTooltip('Оценка 1 из 5'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Оценка 1 из 5'), findsOneWidget);
    expect(find.byTooltip('Оценка 5 из 5'), findsOneWidget);
    final Finder starButton = find.ancestor(
      of: find.byTooltip('Оценка 4 из 5'),
      matching: find.byType(IconButton),
    );
    expect(tester.getSize(starButton).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(starButton).height, greaterThanOrEqualTo(48));
    expect(tester.getSemantics(starButton).getSemanticsData().tooltip, 'Оценка 4 из 5');

    semantics.dispose();
    await unmountApp(tester);
  });

  testWidgets('active shopping trip puts Finish as a bottom CTA', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product p = await h.repo.createManualProduct(name: 'Bananas');
    final ShoppingList list = await h.repo.createShoppingList(name: 'Shop');
    await h.repo.addShoppingItem(listId: list.id, productRef: p.ref, qtyNeeded: 2, unit: 'kg');
    await h.repo.startShoppingList(list.id);

    await tester.pumpWidget(wrapApp(h, ShoppingListScreen(listId: list.id)));
    await settleDatabase(tester);

    expect(find.byTooltip('Начать покупки'), findsNothing);
    final Finder finish = find.byTooltip('Завершить покупки');
    expect(finish, findsOneWidget);
    expect(find.text('Завершить покупки'), findsOneWidget);
    expect(tester.getCenter(finish).dy, greaterThan(640 * 0.65));
    expect(tester.getSize(find.byType(FilledButton)), isNotNull);
    expect(tester.takeException(), isNull);

    await unmountApp(tester);
  });

  testWidgets('active shopping Finish + compact add fit 200% text without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final SemanticsHandle semantics = tester.ensureSemantics();

    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product p = await h.repo.createManualProduct(name: 'Bananas');
    final ShoppingList list = await h.repo.createShoppingList(name: 'Shop');
    await h.repo.addShoppingItem(listId: list.id, productRef: p.ref, qtyNeeded: 2, unit: 'kg');
    await h.repo.startShoppingList(list.id);

    await tester.pumpWidget(wrapApp(h, ShoppingListScreen(listId: list.id)));
    await settleDatabase(tester);

    final Finder finish = find.byTooltip('Завершить покупки');
    final Finder add = find.byTooltip('Добавить товар');
    expect(finish, findsOneWidget);
    expect(add, findsOneWidget);
    expect(tester.getSize(finish).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(add).height, greaterThanOrEqualTo(48));
    expect(tester.takeException(), isNull);

    semantics.dispose();
    await unmountApp(tester);
  });

  testWidgets('product card keeps the verdict above OFF details', (WidgetTester tester) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    await seedPersonalVerdict(
      h,
      gtin: '04605825007430',
      name: 'Milk',
      value: VerdictValue.buy,
      stars: 3,
    );
    await h.repo.updateProduct(ref: '04605825007430', name: 'Milk', ingredients: 'Milk');

    await tester.pumpWidget(wrapApp(h, const ProductCardScreen(productRef: '04605825007430')));
    await settleDatabase(tester);

    expect(
      tester.getTopLeft(find.text('Мой вердикт')).dy,
      lessThan(tester.getTopLeft(find.text('Состав и характеристики')).dy),
    );
    await unmountApp(tester);
  });

  testWidgets('try queue removal can be undone from the snackbar', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product p = await h.repo.createManualProduct(name: 'Yogurt');
    await h.repo.addTryItem(p.ref);

    await tester.pumpWidget(wrapApp(h, const TryQueuePage()));
    await settleDatabase(tester);
    expect(find.text('Yogurt'), findsOneWidget);

    await tester.tap(find.byTooltip('Убрать'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Yogurt'), findsNothing);

    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Yogurt'), findsOneWidget);

    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('deleting a verdict can be undone from the snackbar', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    await seedPersonalVerdict(
      h,
      gtin: '04605825007430',
      name: 'Milk',
      value: VerdictValue.buy,
      stars: 3,
      note: 'good',
    );

    await tester.pumpWidget(wrapApp(h, const ProductCardScreen(productRef: '04605825007430')));
    await settleDatabase(tester);
    expect(find.text('Мой вердикт'), findsOneWidget);

    await tester.ensureVisible(find.text('Удалить вердикт'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить вердикт'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Удалить'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Вердикт удалён'), findsOneWidget);
    expect(find.text('Мой вердикт'), findsNothing);

    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Мой вердикт'), findsOneWidget);
    final List<Verdict> restored = await repoVerdicts(tester, h);
    expect(restored.single.value, VerdictValue.buy);
    expect(restored.single.stars, 3);
    expect(restored.single.note, 'good');

    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('removing a shopping item can be undone with quantity and taken restored', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product p = await h.repo.createManualProduct(name: 'Bananas');
    final ShoppingList list = await h.repo.createShoppingList(name: 'Shop');
    await h.repo.addShoppingItem(
      listId: list.id,
      productRef: p.ref,
      qtyNeeded: 3,
      unit: 'kg',
      note: 'ripe',
    );
    final ShoppingItem before = (await h.repo.shoppingItemForProduct(list.id, p.ref))!;
    await h.repo.setShoppingItemTaken(before.id, 1);

    await tester.pumpWidget(wrapApp(h, ShoppingListScreen(listId: list.id)));
    await settleDatabase(tester);
    await tester.tap(find.text('Bananas'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Удалить из списка'));
    await tester.tap(find.text('Удалить из списка'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Bananas'), findsNothing);

    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Bananas'), findsOneWidget);
    final ShoppingItem restored = (await h.repo.shoppingItemForProduct(list.id, p.ref))!;
    expect(restored.qtyNeeded, 3);
    expect(restored.unit, 'kg');
    expect(restored.note, 'ripe');
    expect(restored.takenQty, 1);

    await drainSnackBars(tester);
    await unmountApp(tester);
  });
}
