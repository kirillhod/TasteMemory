import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tastememory/core/data/setting_keys.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/providers.dart';
import 'package:tastememory/features/scanner/application/scanner_providers.dart';
import 'package:tastememory/features/scanner/presentation/scanner_tab.dart';
import 'package:tastememory/features/shell/home_shell.dart';
import 'package:tastememory/features/shopping/presentation/shopping_list_screen.dart';
import 'package:tastememory/features/shopping/presentation/shopping_lists_page.dart';
import 'package:tastememory/features/shopping/presentation/shopping_scan_flow.dart';
import 'package:tastememory/features/verdict/presentation/product_card_screen.dart';

import '../../support/test_harness.dart';

class _FakeScannerController extends MobileScannerController {
  _FakeScannerController() : super(autoStart: false);

  int startCalls = 0;

  @override
  Future<void> start({CameraFacing? cameraDirection, CameraLensType? cameraLensType}) async {
    startCalls++;
  }

  @override
  Future<void> stop() async {}
}

class _ScanHost extends ConsumerWidget {
  const _ScanHost(this.products);

  final List<Product> products;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final Product product in products)
              TextButton(
                onPressed: () => handleShoppingScanProduct(
                  context: context,
                  ref: ref,
                  productRef: product.ref,
                ),
                child: Text('scan:${product.name}'),
              ),
          ],
        ),
      ),
    );
  }
}

void main() {
  setUpAll(setUpTestHarness);

  testWidgets('shopping lists page: empty state, create, rename and delete a list', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);

    await tester.pumpWidget(wrapApp(h, const ShoppingListsPage()));
    await settleDatabase(tester);
    expect(find.text('Списков пока нет'), findsOneWidget);
    // Active context is shown like other tabs; the privacy banner is gone.
    expect(find.text('Личное'), findsOneWidget);
    expect(find.textContaining('остаются только на этом телефоне'), findsNothing);

    await tester.tap(find.text('Создать список'));
    await tester.pumpAndSettle();
    expect(find.text('Новый список покупок'), findsOneWidget);
    await tester.enterText(
      find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)),
      'На неделю',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Сохранить'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.byType(ShoppingListScreen), findsOneWidget);
    expect(find.text('Список пуст'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.byType(ShoppingListScreen), findsNothing);
    expect(find.text('На неделю'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Переименовать'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)),
      'Суббота',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Сохранить'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Суббота'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить список'));
    await tester.pumpAndSettle();
    expect(find.text('Удалить список?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Удалить'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Списков пока нет'), findsOneWidget);
    final List<ShoppingList>? listsAfterDelete =
        await tester.runAsync(() => h.repo.watchShoppingLists().first);
    expect(listsAfterDelete, isEmpty);

    await unmountApp(tester);
  });

  testWidgets('add items: catalog search and manual product with quantity; duplicate manual reuses product', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    await h.repo.quickAddProduct(gtin14: '04605825007430', name: 'Йогурт');
    final ShoppingList list = await h.repo.createShoppingList(name: 'Дом');

    await tester.pumpWidget(wrapApp(h, ShoppingListScreen(listId: list.id)));
    await settleDatabase(tester);
    expect(find.text('Список пуст'), findsOneWidget);

    // Catalog product.
    await tester.tap(find.text('Добавить товар'));
    await tester.pumpAndSettle();
    expect(find.text('Добавить в список'), findsOneWidget);
    expect(find.text('Йогурт'), findsOneWidget);
    await tester.tap(find.text('Йогурт'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Йогурт'), findsOneWidget);
    expect(find.text('1 шт'), findsOneWidget);
    await drainSnackBars(tester);

    // Manual product: Яблоки Гала — 3 шт.
    await tester.tap(find.text('Добавить товар'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Создать товар без кода'));
    await tester.pumpAndSettle();
    expect(find.text('Товар без штрихкода'), findsOneWidget);
    final Finder dialog = find.byType(AlertDialog);
    await tester.enterText(
      find.descendant(of: dialog, matching: find.byType(TextField)).first,
      'Яблоки Гала',
    );
    await tester.tap(find.descendant(of: dialog, matching: find.byIcon(Icons.add_circle_outline)));
    await tester.pump();
    await tester.tap(find.descendant(of: dialog, matching: find.byIcon(Icons.add_circle_outline)));
    await tester.pump();
    expect(find.descendant(of: dialog, matching: find.text('3')), findsOneWidget);
    await tester.tap(find.descendant(of: dialog, matching: find.widgetWithText(FilledButton, 'Сохранить')));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Яблоки Гала'), findsOneWidget);
    expect(find.text('3 шт'), findsOneWidget);
    await drainSnackBars(tester);
    List<ShoppingItem> items = await tester.runAsync(() => h.repo.shoppingItemsForList(list.id)) ?? <ShoppingItem>[];
    expect(items, hasLength(2));
    final List<Product> productsNow = await repoProducts(tester, h);
    final Product apples = productsNow.singleWhere((Product p) => p.name == 'Яблоки Гала');
    expect(apples.gtin, isNull);
    ShoppingItem applesItem = items.singleWhere((ShoppingItem item) => item.productRef == apples.ref);
    expect(applesItem.qtyNeeded, 3);
    expect(applesItem.unit, 'шт');

    // Adding the same manual name again reuses the manual catalog product and increases quantity.
    final List<Product> before = await repoProducts(tester, h);
    await tester.tap(find.text('Добавить товар'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Создать товар без кода'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(of: dialog, matching: find.byType(TextField)).first,
      'яблоки гала',
    );
    await tester.tap(find.descendant(of: dialog, matching: find.widgetWithText(FilledButton, 'Сохранить')));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect((await repoProducts(tester, h)).length, before.length);
    items = await tester.runAsync(() => h.repo.shoppingItemsForList(list.id)) ?? <ShoppingItem>[];
    applesItem = items.singleWhere((ShoppingItem item) => item.productRef == apples.ref);
    expect(applesItem.qtyNeeded, 4);
    expect(find.text('4 шт'), findsOneWidget);
    await drainSnackBars(tester);

    // Search with no matches distinguishes "nothing found" from an empty catalog
    // and offers to create the typed product without a code.
    await tester.tap(find.text('Добавить товар'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'сыр');
    await tester.pump();
    expect(find.text('Ничего не найдено'), findsOneWidget);
    expect(find.text('В каталоге пока нет товаров'), findsNothing);
    expect(find.text('Создать «сыр» без кода'), findsOneWidget);
    await tester.tap(find.text('Создать «сыр» без кода'));
    await tester.pumpAndSettle();
    final Finder createDialog = find.byType(AlertDialog);
    expect(
      tester.widget<TextField>(
        find.descendant(of: createDialog, matching: find.byType(TextField)).first,
      ).controller?.text,
      'сыр',
    );
    await tester.tap(find.descendant(of: createDialog, matching: find.text('Отмена')));
    await tester.pumpAndSettle();
    await unmountApp(tester);
  });

  testWidgets('active shopping keeps a compact add (+) next to Finish and adds items', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product bread = await h.repo.createManualProduct(name: 'Хлеб');
    await h.repo.createManualProduct(name: 'Молоко');
    final ShoppingList list = await h.repo.createShoppingList(name: 'Дом');
    await h.repo.addShoppingItem(listId: list.id, productRef: bread.ref, qtyNeeded: 1, unit: 'шт');
    await h.repo.startShoppingList(list.id);

    await tester.pumpWidget(wrapApp(h, ShoppingListScreen(listId: list.id)));
    await settleDatabase(tester);

    expect(find.text('Идёт покупка'), findsOneWidget);
    expect(find.text('Добавить товар'), findsNothing);
    final Finder finish = find.byTooltip('Завершить покупки');
    final Finder add = find.byTooltip('Добавить товар');
    expect(finish, findsOneWidget);
    expect(add, findsOneWidget);

    // The add button is a compact 48 dp icon on the same line, to the right of Finish.
    final Finder addButton = find.ancestor(
      of: add,
      matching: find.byType(IconButton),
    );
    expect(tester.getSize(addButton).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(addButton).height, greaterThanOrEqualTo(48));
    expect(
      (tester.getCenter(finish).dy - tester.getCenter(add).dy).abs(),
      lessThan(1),
    );
    expect(tester.getCenter(add).dx, greaterThan(tester.getCenter(finish).dx));

    // Tapping the plus opens the normal add sheet even during an active trip.
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(find.text('Добавить в список'), findsOneWidget);
    await tester.tap(find.text('Молоко'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Молоко'), findsOneWidget);
    final List<ShoppingItem> items =
        await tester.runAsync(() => h.repo.shoppingItemsForList(list.id)) ??
        <ShoppingItem>[];
    expect(items, hasLength(2));
    expect(find.byTooltip('Завершить покупки'), findsOneWidget);
    expect(find.text('Идёт покупка'), findsOneWidget);
    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('shopping list screen: plan mode +/- edits qty, active mode tracks taken, reusable finish', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product bananas = await h.repo.createManualProduct(name: 'Бананы');
    final Product oranges = await h.repo.createManualProduct(name: 'Апельсины');
    final ShoppingList list = await h.repo.createShoppingList(name: 'Дом');
    await h.repo.addShoppingItem(listId: list.id, productRef: bananas.ref, qtyNeeded: 1, unit: 'шт');
    await h.repo.addShoppingItem(listId: list.id, productRef: oranges.ref, qtyNeeded: 2, unit: 'шт');

    await tester.pumpWidget(wrapApp(h, ShoppingListScreen(listId: list.id)));
    await settleDatabase(tester);
    expect(find.text('Бананы'), findsOneWidget);
    expect(find.text('Апельсины'), findsOneWidget);
    // Outside shopping the row shows planned quantity, not taken/needed.
    expect(find.text('Покупка не начата'), findsOneWidget);
    expect(find.text('Идёт покупка'), findsNothing);
    expect(find.text('Добавить товар'), findsOneWidget);
    expect(find.text('1 шт'), findsOneWidget);
    expect(find.text('2 шт'), findsOneWidget);
    expect(find.text('0/1'), findsNothing);
    expect(find.text('0/2'), findsNothing);
    expect(find.textContaining('Нужно:'), findsNothing);
    expect(find.textContaining('Взято:'), findsNothing);
    expect(
      tester.getTopLeft(find.text('Бананы')).dy < tester.getTopLeft(find.text('Апельсины')).dy,
      isTrue,
    );

    // Alphabetical sort.
    await tester.tap(find.byIcon(Icons.sort));
    await tester.pumpAndSettle();
    await tester.tap(find.text('По алфавиту'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Апельсины')).dy < tester.getTopLeft(find.text('Бананы')).dy,
      isTrue,
    );

    Finder itemCard(String name) =>
        find.ancestor(of: find.text(name), matching: find.byType(Card));

    // Plan mode: quick + adds needed quantity (2 -> 3), never marks taken
    // and never moves the item to the Bought section.
    await tester.tap(
      find.descendant(of: itemCard('Апельсины'), matching: find.byIcon(Icons.add_circle_outline)),
    );
    await settleDatabase(tester);
    expect(find.text('3 шт'), findsOneWidget);
    expect(find.text('Взято (1)'), findsNothing);
    List<ShoppingItem> current =
        await tester.runAsync(() => h.repo.shoppingItemsForList(list.id)) ?? <ShoppingItem>[];
    ShoppingItem orangesItem =
        current.singleWhere((ShoppingItem item) => item.productRef == oranges.ref);
    expect(orangesItem.qtyNeeded, 3);
    expect(orangesItem.takenQty, 0);

    // Start shopping stays on the list screen, activates it and resets progress.
    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(ShoppingListScreen)),
    );
    await tester.tap(find.byTooltip('Начать покупки'));
    await settleDatabase(tester);
    expect(container.read(activeShoppingListIdProvider), list.id);
    expect(find.byType(ShoppingListScreen), findsOneWidget);
    expect(find.byTooltip('Завершить покупки'), findsOneWidget);
    expect(find.text('Идёт покупка'), findsOneWidget);
    expect(find.text('Покупка не начата'), findsNothing);
    expect(find.text('Добавить товар'), findsNothing);
    expect(find.byTooltip('Добавить товар'), findsOneWidget);
    expect(find.text('0/3'), findsOneWidget);
    expect(find.text('0/1'), findsOneWidget);
    expect(find.text('Взято (1)'), findsNothing);

    // Active shopping: quick + now tracks taken 0/3 -> 1/3 -> 2/3 -> 3/3
    // and moves the item to the bottom "Bought" section without changing qty.
    for (int i = 0; i < 3; i++) {
      await tester.tap(
        find.descendant(of: itemCard('Апельсины'), matching: find.byIcon(Icons.add_circle_outline)),
      );
      await settleDatabase(tester);
    }
    expect(find.text('3/3'), findsOneWidget);
    expect(find.text('Взято (1)'), findsOneWidget);
    current =
        await tester.runAsync(() => h.repo.shoppingItemsForList(list.id)) ?? <ShoppingItem>[];
    orangesItem = current.singleWhere((ShoppingItem item) => item.productRef == oranges.ref);
    expect(orangesItem.qtyNeeded, 3);
    expect(orangesItem.takenQty, 3);

    // Quick minus moves it out of Bought back to the main list.
    await tester.tap(
      find.descendant(of: itemCard('Апельсины'), matching: find.byIcon(Icons.remove_circle_outline)),
    );
    await settleDatabase(tester);
    expect(find.text('2/3'), findsOneWidget);
    expect(find.text('Взято (1)'), findsNothing);

    // Finish asks for confirmation; cancel keeps the active trip and progress.
    await tester.tap(find.byTooltip('Завершить покупки'));
    await tester.pumpAndSettle();
    expect(find.text('Завершить покупки?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Отмена'));
    await tester.pumpAndSettle();
    expect(container.read(activeShoppingListIdProvider), list.id);
    expect(find.text('Идёт покупка'), findsOneWidget);
    expect(find.text('2/3'), findsOneWidget);

    // Confirmed finish resets taken progress, keeps planned quantities and items.
    await tester.tap(find.byTooltip('Завершить покупки'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Завершить'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(container.read(activeShoppingListIdProvider), isNull);
    expect(find.byTooltip('Начать покупки'), findsOneWidget);
    expect(find.text('Покупка не начата'), findsOneWidget);
    expect(find.text('Идёт покупка'), findsNothing);
    expect(find.text('Добавить товар'), findsOneWidget);
    expect(find.text('Взято (1)'), findsNothing);
    expect(find.text('1 шт'), findsOneWidget);
    expect(find.text('3 шт'), findsOneWidget);
    expect(find.text('Бананы'), findsOneWidget);
    expect(find.text('Апельсины'), findsOneWidget);

    // Edit item: quantity 1 -> 2, unit -> кг (taken stepper is hidden in plan mode).
    await tester.tap(find.text('Бананы'));
    await tester.pumpAndSettle();
    expect(find.text('Позиция списка'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('shoppingEditTakenPlus')), findsNothing);
    await tester.tap(find.byKey(const ValueKey<String>('shoppingEditQtyPlus')));
    await tester.pump();
    await tester.enterText(find.byType(TextField).last, 'кг');
    await tester.tap(find.widgetWithText(FilledButton, 'Сохранить'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('2 кг'), findsOneWidget);
    final List<ShoppingItem> afterEdit =
        await tester.runAsync(() => h.repo.shoppingItemsForList(list.id)) ?? <ShoppingItem>[];
    final ShoppingItem edited =
        afterEdit.firstWhere((ShoppingItem item) => item.productRef == bananas.ref);
    expect(edited.qtyNeeded, 2);
    expect(edited.unit, 'кг');
    await unmountApp(tester);
  });

  testWidgets('shopping scan flow: last unit auto-takes with Undo, partial asks, already taken, not in list auto-adds as taken', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product chips = await h.repo.createManualProduct(name: 'Чипсы');
    final Product cookies = await h.repo.createManualProduct(name: 'Печенье');
    final Product water = await h.repo.createManualProduct(name: 'Вода');
    final Product juice = await h.repo.createManualProduct(name: 'Сок');
    final ShoppingList list = await h.repo.createShoppingList(name: 'Дом');
    await h.repo.addShoppingItem(listId: list.id, productRef: chips.ref, qtyNeeded: 1, unit: 'шт');
    await h.repo.addShoppingItem(listId: list.id, productRef: cookies.ref, qtyNeeded: 2, unit: 'шт');
    await h.repo.startShoppingList(list.id);

    await tester.pumpWidget(
      wrapApp(h, _ScanHost(<Product>[chips, cookies, water, juice])),
    );
    await settleDatabase(tester);

    // 1 remaining: immediate taken + Undo.
    await tester.tap(find.text('scan:Чипсы'));
    await tester.pumpAndSettle();
    expect(find.text('Взято: Чипсы'), findsOneWidget);
    expect(find.text('Отменить'), findsOneWidget);
    ShoppingItem item = (await tester.runAsync<ShoppingItem?>(() => h.repo.shoppingItemForProduct(list.id, chips.ref)))!;
    expect(item.takenQty, 1);
    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    item = (await tester.runAsync<ShoppingItem?>(() => h.repo.shoppingItemForProduct(list.id, chips.ref)))!;
    expect(item.takenQty, 0);
    await drainSnackBars(tester);

    // 2 remaining: confirmation sheet, take 1; the last 1 then auto-takes.
    await tester.tap(find.text('scan:Печенье'));
    await tester.pumpAndSettle();
    expect(find.text('Товар из списка'), findsOneWidget);
    expect(find.text('0/2'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Отметить взятыми: 1'));
    await tester.pumpAndSettle();
    item = (await tester.runAsync<ShoppingItem?>(() => h.repo.shoppingItemForProduct(list.id, cookies.ref)))!;
    expect(item.takenQty, 1);
    await drainSnackBars(tester);

    await tester.tap(find.text('scan:Печенье'));
    await tester.pumpAndSettle();
    expect(find.text('Товар из списка'), findsNothing);
    item = (await tester.runAsync<ShoppingItem?>(() => h.repo.shoppingItemForProduct(list.id, cookies.ref)))!;
    expect(item.takenQty, 2);
    await drainSnackBars(tester);

    // Already taken: honest notice, no increment.
    await tester.tap(find.text('scan:Печенье'));
    await tester.pumpAndSettle();
    expect(find.text('Уже взято: Печенье'), findsOneWidget);
    item = (await tester.runAsync<ShoppingItem?>(() => h.repo.shoppingItemForProduct(list.id, cookies.ref)))!;
    expect(item.takenQty, 2);
    await drainSnackBars(tester);

    // Not in list: scanning adds the product (needed 1) and takes it at once;
    // Undo removes the newly added line.
    await tester.tap(find.text('scan:Вода'));
    await tester.pumpAndSettle();
    expect(find.text('Взято: Вода'), findsOneWidget);
    expect(find.text('Отменить'), findsOneWidget);
    item = (await tester.runAsync<ShoppingItem?>(() => h.repo.shoppingItemForProduct(list.id, water.ref)))!;
    expect(item.qtyNeeded, 1);
    expect(item.takenQty, 1);
    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(
      await tester.runAsync<ShoppingItem?>(() => h.repo.shoppingItemForProduct(list.id, water.ref)),
      isNull,
    );
    await drainSnackBars(tester);

    // Another unlisted product is also auto-added as taken (no add-only sheet).
    await tester.tap(find.text('scan:Сок'));
    await tester.pumpAndSettle();
    item = (await tester.runAsync<ShoppingItem?>(() => h.repo.shoppingItemForProduct(list.id, juice.ref)))!;
    expect(item.qtyNeeded, 1);
    expect(item.takenQty, 1);
    expect(find.text('Взято: Сок'), findsOneWidget);
    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('scan with several active lists uses the explicitly chosen target list (ADR-076)', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product chips = await h.repo.createManualProduct(name: 'Чипсы');
    final Product cookies = await h.repo.createManualProduct(name: 'Печенье');
    final Product water = await h.repo.createManualProduct(name: 'Вода');
    final ShoppingList food = await h.repo.createShoppingList(name: 'Продукты');
    final ShoppingList gifts = await h.repo.createShoppingList(name: 'Подарки');
    await h.repo.addShoppingItem(listId: food.id, productRef: chips.ref, qtyNeeded: 1);
    await h.repo.addShoppingItem(listId: gifts.id, productRef: cookies.ref, qtyNeeded: 1);
    await h.repo.startShoppingList(food.id);
    await h.repo.startShoppingList(gifts.id);

    await tester.pumpWidget(
      wrapApp(h, _ScanHost(<Product>[chips, water])),
    );
    await settleDatabase(tester);

    // Current target is gifts: scanning chips adds it there even though food
    // already plans chips — the explicit target always wins (ADR-076).
    await tester.tap(find.text('scan:Чипсы'));
    await tester.pumpAndSettle();
    expect(
      (await tester.runAsync<ShoppingItem?>(() => h.repo.shoppingItemForProduct(gifts.id, chips.ref)))!
          .takenQty,
      1,
    );
    final ShoppingItem? foodChips =
        await tester.runAsync<ShoppingItem?>(() => h.repo.shoppingItemForProduct(food.id, chips.ref));
    expect(foodChips, isNotNull);
    expect(foodChips!.takenQty, 0);
    await drainSnackBars(tester);

    // Explicitly choose food as the scanner target: the next scan goes to food.
    await tester.runAsync(() => h.repo.focusShoppingList(food.id));
    await settleDatabase(tester);
    await tester.tap(find.text('scan:Вода'));
    await tester.pumpAndSettle();
    expect(
      (await tester.runAsync<ShoppingItem?>(() => h.repo.shoppingItemForProduct(food.id, water.ref)))!
          .takenQty,
      1,
    );
    expect(
      await tester.runAsync<ShoppingItem?>(() => h.repo.shoppingItemForProduct(gifts.id, water.ref)),
      isNull,
    );
    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('product card adds a product to an existing or a new shopping list', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product yogurt = await h.repo.quickAddProduct(gtin14: '04605825007430', name: 'Йогурт');

    await tester.pumpWidget(wrapApp(h, ProductCardScreen(productRef: yogurt.ref)));
    await settleDatabase(tester);
    await tester.tap(find.byIcon(Icons.playlist_add));
    await tester.pumpAndSettle();
    expect(find.text('В какой список добавить?'), findsOneWidget);
    expect(find.text('Списков пока нет — создайте первый.'), findsOneWidget);
    await tester.tap(find.text('Новый список…'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)),
      'Дом',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Сохранить'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Добавлено в «Дом»'), findsOneWidget);
    final List<ShoppingList> lists =
        (await tester.runAsync(() => h.repo.watchShoppingLists().first))!;
    expect(lists.single.name, 'Дом');
    final List<ShoppingItem> items = await h.repo.shoppingItemsForList(lists.single.id);
    expect(items.single.productRef, yogurt.ref);
    expect(items.single.qtyNeeded, 1);
    await drainSnackBars(tester);

    // Second add to the existing list increases the quantity.
    await tester.tap(find.byIcon(Icons.playlist_add));
    await tester.pumpAndSettle();
    expect(find.text('Дом'), findsOneWidget);
    await tester.tap(find.text('Дом'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Количество увеличено в «Дом»'), findsOneWidget);
    expect((await h.repo.shoppingItemsForList(lists.single.id)).single.qtyNeeded, 2);
    expect(await h.repo.getSetting(SettingKeys.activeShoppingListId), isNot(lists.single.id));
    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('active list replaces the lists overview inside the tab; back returns to overview', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product bread = await h.repo.createManualProduct(name: 'Хлеб');
    final ShoppingList list = await h.repo.createShoppingList(name: 'Дом');
    await h.repo.addShoppingItem(listId: list.id, productRef: bread.ref, qtyNeeded: 1, unit: 'шт');
    await h.repo.startShoppingList(list.id);

    await tester.pumpWidget(wrapApp(h, const ShoppingListsPage()));
    await settleDatabase(tester);
    // Active list replaces the overview without extra taps.
    expect(find.byType(ShoppingListScreen), findsOneWidget);
    expect(find.text('Идёт покупка'), findsOneWidget);
    expect(find.text('Создать список'), findsNothing);
    expect(find.text('Добавить товар'), findsNothing);
    expect(find.byTooltip('Добавить товар'), findsOneWidget);

    // Back returns to the overview with the active badge; the card reopens it.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.byType(ShoppingListScreen), findsNothing);
    expect(find.text('Создать список'), findsOneWidget);
    expect(find.text('идёт покупка'), findsOneWidget);
    await tester.tap(find.text('Дом'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.byType(ShoppingListScreen), findsOneWidget);
    expect(find.text('Идёт покупка'), findsOneWidget);
    await unmountApp(tester);
  });

  testWidgets('several lists can be in progress at once and keep taken progress when switching (ADR-055)', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product bread = await h.repo.createManualProduct(name: 'Хлеб');
    final Product soap = await h.repo.createManualProduct(name: 'Мыло');
    final ShoppingList food = await h.repo.createShoppingList(name: 'Продукты');
    final ShoppingList gifts = await h.repo.createShoppingList(name: 'Подарки');
    await h.repo.addShoppingItem(listId: food.id, productRef: bread.ref, qtyNeeded: 2, unit: 'шт');
    await h.repo.addShoppingItem(listId: gifts.id, productRef: soap.ref, qtyNeeded: 1, unit: 'шт');

    await tester.pumpWidget(wrapApp(h, const ShoppingListsPage()));
    await settleDatabase(tester);

    Finder itemCard(String name) =>
        find.ancestor(of: find.text(name), matching: find.byType(Card));

    // Store A: start food and take part of it.
    await tester.tap(find.text('Продукты'));
    await settleDatabase(tester);
    await tester.tap(find.byTooltip('Начать покупки'));
    await settleDatabase(tester);
    await tester.tap(
      find.descendant(of: itemCard('Хлеб'), matching: find.byIcon(Icons.add_circle_outline)),
    );
    await settleDatabase(tester);
    expect(find.text('1/2'), findsOneWidget);

    // Back to overview, open gifts and start it without finishing food.
    await tester.tap(find.byType(BackButton));
    await settleDatabase(tester);
    expect(find.text('идёт покупка'), findsOneWidget);
    await tester.tap(find.text('Подарки'));
    await settleDatabase(tester);
    await tester.tap(find.byTooltip('Начать покупки'));
    await settleDatabase(tester);
    await tester.tap(
      find.descendant(of: itemCard('Мыло'), matching: find.byIcon(Icons.add_circle_outline)),
    );
    await settleDatabase(tester);
    expect(find.text('1/1'), findsOneWidget);

    // With two trips active the tab shows the overview; both carry the badge.
    await tester.tap(find.byType(BackButton));
    await settleDatabase(tester);
    expect(find.byType(ShoppingListScreen), findsNothing);
    expect(find.text('идёт покупка'), findsNWidgets(2));

    // Store D: returning to food shows its saved progress, not a reset list.
    await tester.tap(find.text('Продукты'));
    await settleDatabase(tester);
    expect(find.text('Идёт покупка'), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget);
    expect(find.text('0/2'), findsNothing);
    expect(find.text('Добавить товар'), findsNothing);
    expect(find.byTooltip('Добавить товар'), findsOneWidget);

    // Finishing food resets only food; gifts stays active and keeps progress.
    await tester.tap(find.byTooltip('Завершить покупки'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Завершить'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Покупка не начата'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await settleDatabase(tester);
    expect(find.text('идёт покупка'), findsOneWidget);
    await tester.tap(find.text('Подарки'));
    await settleDatabase(tester);
    expect(find.text('Идёт покупка'), findsOneWidget);
    expect(find.text('1/1'), findsOneWidget);
    await unmountApp(tester);
  });

  testWidgets('lists tab follows the active context; group lists are created in the group (ADR-040)', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: true);
    final GroupManifest group = await h.repo.createGroup(name: 'Семья');
    final ShoppingList personal = await h.repo.createShoppingList(name: 'Личный список');

    await tester.pumpWidget(wrapApp(h, const ShoppingListsPage()));
    await settleDatabase(tester);
    // Group context: the context switcher shows the group, personal lists are hidden.
    expect(find.text('Семья'), findsOneWidget);
    expect(find.text('Личный список'), findsNothing);
    expect(find.text('Списков пока нет'), findsOneWidget);

    await tester.tap(find.text('Создать список'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)),
      'Групповой',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Сохранить'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.byType(ShoppingListScreen), findsOneWidget);
    final List<ShoppingList> groupLists =
        (await tester.runAsync(() => h.repo.watchShoppingLists(space: Space.group, groupId: group.groupId).first))!;
    expect(groupLists.single.name, 'Групповой');
    expect(groupLists.single.groupId, group.groupId);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Групповой'), findsOneWidget);
    // Group lists carry a group badge in the overview.
    expect(find.text('Группа'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить список'));
    await tester.pumpAndSettle();
    expect(find.textContaining('у всех участников группы'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Удалить'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Списков пока нет'), findsOneWidget);
    // Personal list survives the group list tombstone and is still local.
    final List<ShoppingList>? personalLists = await tester.runAsync(
      () => h.repo.watchShoppingLists(space: Space.personal).first,
    );
    expect(personalLists, hasLength(1));
    expect((await h.repo.shoppingListById(personal.id)), isNotNull);
    await unmountApp(tester);
  });

  testWidgets('group list: "for whom" assignee and group opinion hints in shopping mode (ADR-040)', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Я', withFamily: true);
    await h.repo.createGroup(name: 'Семья');
    final Product cheese =
        await h.repo.quickAddProduct(gtin14: '05449000000996', name: 'Сыр');
    await h.repo.putVerdict(
      productRef: cheese.ref,
      space: Space.group,
      value: VerdictValue.buy,
    );
    await seedFamilyOpinion(
      h,
      productRef: cheese.ref,
      productName: 'Сыр',
      value: VerdictValue.never,
      note: 'Не любит',
    );
    final ShoppingList list = await h.repo.createShoppingList(
      name: 'Пикник',
      space: Space.group,
    );
    await h.repo.addShoppingItem(
      listId: list.id,
      productRef: cheese.ref,
      qtyNeeded: 2,
      unit: 'шт',
    );

    await tester.pumpWidget(wrapApp(h, ShoppingListScreen(listId: list.id)));
    await settleDatabase(tester);

    // Plan mode: the item editor offers the group members ("for whom").
    await tester.tap(find.text('Сыр'));
    await tester.pumpAndSettle();
    expect(find.text('Для кого'), findsOneWidget);
    expect(find.text('Для всех'), findsOneWidget);
    await tester.tap(find.text('👩 Мама'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Сохранить'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(
      (await h.repo.shoppingItemForProduct(list.id, cheese.ref))!.assigneeId,
      'mom',
    );
    expect(find.text('Для: 👩 Мама'), findsOneWidget);
    // Group opinions are shown in shopping mode, not in plan mode.
    expect(find.textContaining('Для: Мама —'), findsNothing);

    await tester.tap(find.byIcon(Icons.shopping_cart_checkout));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Идёт покупка'), findsOneWidget);
    // Pinned assignee verdict (never) + all active members' opinions.
    expect(find.text('Для: Мама — Не беру'), findsOneWidget);
    expect(find.byTooltip('Мама: Не беру'), findsOneWidget);
    expect(find.byTooltip('Я: Беру'), findsOneWidget);
    await unmountApp(tester);
  });

  testWidgets('shopping list opens inside the Lists tab keeping bottom navigation for quick scan', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product milk = await h.repo.createManualProduct(name: 'Молоко');
    final ShoppingList list = await h.repo.createShoppingList(name: 'Дом');
    await h.repo.addShoppingItem(listId: list.id, productRef: milk.ref, qtyNeeded: 1, unit: 'шт');
    final _FakeScannerController camera = _FakeScannerController();

    await tester.pumpWidget(
      wrapApp(
        h,
        const HomeShell(),
        overrides: [scannerControllerProvider.overrideWithValue(camera)],
      ),
    );
    // Scanner animations keep repeating, so pump fixed frames (no settle).
    Future<void> pumpShell() async {
      for (int i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    await pumpShell();
    await tester.tap(find.text('Списки'));
    await pumpShell();

    await tester.tap(find.text('Дом'));
    await pumpShell();
    expect(find.byType(ShoppingListsPage), findsOneWidget);
    expect(find.byType(ShoppingListScreen), findsOneWidget);
    expect(find.text('Покупка не начата'), findsOneWidget);
    // The bottom navigation is still visible; one tap jumps to Scan.
    expect(find.byType(NavigationBar), findsOneWidget);
    await tester.tap(find.text('Скан'));
    await tester.pump();
    final Finder scannerTab = find.byType(ScannerTab, skipOffstage: false);
    expect(tester.widget<ScannerTab>(scannerTab).active, isTrue);
    expect(camera.startCalls, 1);
    await unmountApp(tester);
  });
}
