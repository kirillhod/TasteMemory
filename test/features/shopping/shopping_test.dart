import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/data/setting_keys.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/providers.dart';
import 'package:tastememory/features/shell/home_tab.dart';
import 'package:tastememory/features/shopping/presentation/shopping_list_screen.dart';
import 'package:tastememory/features/shopping/presentation/shopping_lists_page.dart';
import 'package:tastememory/features/shopping/presentation/shopping_scan_flow.dart';
import 'package:tastememory/features/verdict/presentation/product_card_screen.dart';

import '../../support/test_harness.dart';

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
    expect(find.text('Нужно: 1 шт'), findsOneWidget);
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
    expect(find.text('Нужно: 3 шт'), findsOneWidget);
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
    expect(find.text('Нужно: 4 шт'), findsOneWidget);
    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('shopping list screen: bought section, filters, sorting, edit, clear bought and active session', (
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
    final ShoppingItem orangesItem = (await h.repo.addShoppingItem(
      listId: list.id,
      productRef: oranges.ref,
      qtyNeeded: 2,
      unit: 'шт',
    )).item;

    await tester.pumpWidget(wrapApp(h, ShoppingListScreen(listId: list.id)));
    await settleDatabase(tester);
    expect(find.text('Бананы'), findsOneWidget);
    expect(find.text('Апельсины'), findsOneWidget);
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

    // Mark oranges fully bought: it moves to the bottom "Bought" section.
    await tester.tap(find.byType(Checkbox).first);
    await settleDatabase(tester);
    expect(find.text('Куплено (1)'), findsOneWidget);
    expect((await tester.runAsync<ShoppingItem?>(() => h.repo.shoppingItemById(orangesItem.id)))!.isBought, isTrue);
    expect(
      tester.getTopLeft(find.text('Бананы')).dy < tester.getTopLeft(find.text('Апельсины')).dy,
      isTrue,
    );

    // Filters.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Куплено'));
    await tester.pumpAndSettle();
    expect(find.text('Апельсины'), findsOneWidget);
    expect(find.text('Бананы'), findsNothing);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Купить'));
    await tester.pumpAndSettle();
    expect(find.text('Бананы'), findsOneWidget);
    expect(find.text('Апельсины'), findsNothing);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Все'));
    await tester.pumpAndSettle();
    expect(find.text('Бананы'), findsOneWidget);
    expect(find.text('Апельсины'), findsOneWidget);

    // Edit item: quantity 1 -> 2, unit -> кг.
    await tester.tap(find.text('Бананы'));
    await tester.pumpAndSettle();
    expect(find.text('Позиция списка'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add_circle_outline).first);
    await tester.pump();
    await tester.enterText(find.byType(TextField).last, 'кг');
    await tester.tap(find.widgetWithText(FilledButton, 'Сохранить'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    final List<ShoppingItem> afterEdit = await tester.runAsync(() => h.repo.shoppingItemsForList(list.id)) ?? <ShoppingItem>[];
    final ShoppingItem edited = afterEdit.firstWhere((ShoppingItem item) => item.productRef == bananas.ref);
    expect(edited.qtyNeeded, 2);
    expect(edited.unit, 'кг');

    // Clear bought (oranges) with confirmation.
    await tester.tap(find.text('Очистить купленное'));
    await tester.pumpAndSettle();
    expect(find.text('Очистить купленное?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Очистить'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Апельсины'), findsNothing);
    expect(find.text('Бананы'), findsOneWidget);
    await drainSnackBars(tester);

    // Start shopping sets the active list and switches to the Scan tab.
    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(ShoppingListScreen)),
    );
    await tester.tap(find.text('Начать покупки'));
    await settleDatabase(tester);
    expect(container.read(activeShoppingListIdProvider), list.id);
    expect(container.read(homeTabProvider), HomeTab.scan);
    expect(find.text('Завершить покупки'), findsOneWidget);
    expect(find.text('Покупки: Дом'), findsOneWidget);

    await tester.tap(find.text('Завершить покупки'));
    await settleDatabase(tester);
    expect(container.read(activeShoppingListIdProvider), isNull);
    expect(find.text('Начать покупки'), findsOneWidget);
    await unmountApp(tester);
  });

  testWidgets('shopping scan flow: last unit auto-takes with Undo, partial asks, already taken, not in list', (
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
    await h.repo.setActiveShoppingList(list.id);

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
    expect(find.text('Нужно: 2 шт'), findsOneWidget);
    expect(find.text('Взято: 0 из 2'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Взял(а) 1'));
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

    // Not in list: add and take 1, Undo removes the new line.
    await tester.tap(find.text('scan:Вода'));
    await tester.pumpAndSettle();
    expect(find.text('Товара нет в списке'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Добавить и взять 1'));
    await tester.pumpAndSettle();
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

    // Not in list: add only (stays unbought).
    await tester.tap(find.text('scan:Сок'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Добавить в список'));
    await tester.pumpAndSettle();
    item = (await tester.runAsync<ShoppingItem?>(() => h.repo.shoppingItemForProduct(list.id, juice.ref)))!;
    expect(item.qtyNeeded, 1);
    expect(item.takenQty, 0);
    expect(find.text('Добавлено в «Дом»'), findsOneWidget);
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
}
