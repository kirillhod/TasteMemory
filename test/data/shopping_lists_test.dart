import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/data/setting_keys.dart';
import 'package:tastememory/core/data/tastememory_repository.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/export_format.dart';

import '../support/test_harness.dart';

void main() {
  setUpTestHarness();

  test('personal shopping lists: create/rename/delete, catalog + manual products, quantities, taken progress, start/finish reset', () async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Я', withFamily: false);
    final Product yogurt = await h.repo.quickAddProduct(gtin14: '04605825007430', name: 'Йогурт');
    final Product apples = await h.repo.createManualProduct(name: 'Яблоки Гала');

    final ShoppingList list = await h.repo.createShoppingList(name: 'На неделю');
    expect((await h.repo.watchShoppingLists().first).single.name, 'На неделю');
    await h.repo.renameShoppingList(list.id, 'Суббота');
    expect((await h.repo.shoppingListById(list.id))!.name, 'Суббота');

    // Catalog product: adding twice increases the needed quantity.
    final ShoppingAddResult first = await h.repo.addShoppingItem(
      listId: list.id,
      productRef: yogurt.ref,
      qtyNeeded: 1,
      unit: 'шт',
    );
    expect(first.created, isTrue);
    final ShoppingAddResult second = await h.repo.addShoppingItem(
      listId: list.id,
      productRef: yogurt.ref,
      qtyNeeded: 2,
      unit: 'шт',
    );
    expect(second.created, isFalse);
    expect(second.item.qtyNeeded, 3);

    // Manual product without a barcode is a catalog product with UUID ref.
    final ShoppingItem applesItem = (await h.repo.addShoppingItem(
      listId: list.id,
      productRef: apples.ref,
      qtyNeeded: 10,
      unit: 'шт',
    )).item;
    expect(apples.gtin, isNull);
    expect(apples.ref, apples.localId);
    expect((await h.repo.productByRef(apples.ref))!.name, 'Яблоки Гала');
    expect(applesItem.qtyNeeded, 10);

    // Local taken progress is clamped to the needed quantity.
    ShoppingItem taken = await h.repo.setShoppingItemTaken(second.item.id, 2);
    expect(taken.takenQty, 2);
    expect(taken.isBought, isFalse);
    expect(taken.remaining, 1);
    taken = await h.repo.setShoppingItemTaken(second.item.id, 99);
    expect(taken.takenQty, 3);
    expect(taken.isBought, isTrue);

    // Editing the planned quantity clamps takenQty; omitting unit keeps it, null clears.
    ShoppingItem updated = await h.repo.updateShoppingItem(
      id: applesItem.id,
      qtyNeeded: 4,
      unit: 'кг',
    );
    expect(updated.qtyNeeded, 4);
    expect(updated.unit, 'кг');
    updated = await h.repo.updateShoppingItem(id: updated.id, unit: null);
    expect(updated.unit, isNull);
    final ShoppingItem clamped = await h.repo.updateShoppingItem(
      id: second.item.id,
      qtyNeeded: 1,
    );
    expect(clamped.takenQty, 1);

    // Start/finish shopping reset local taken progress; items stay forever.
    await h.repo.setShoppingItemTaken(applesItem.id, 1);
    await h.repo.startShoppingList(list.id);
    expect(await h.repo.getSetting(SettingKeys.activeShoppingListId), list.id);
    List<ShoppingItem> reset = await h.repo.shoppingItemsForList(list.id);
    expect(reset.every((ShoppingItem item) => item.takenQty == 0), isTrue);

    await h.repo.setShoppingItemTaken(applesItem.id, 2);
    await h.repo.finishShoppingList(list.id);
    expect(await h.repo.getSetting(SettingKeys.activeShoppingListId), '');
    reset = await h.repo.shoppingItemsForList(list.id);
    expect(reset, hasLength(2));
    expect(reset.every((ShoppingItem item) => item.takenQty == 0), isTrue);

    // Remove item and delete list.
    await h.repo.removeShoppingItem(applesItem.id);
    expect(await h.repo.shoppingItemsForList(list.id), hasLength(1));

    final ShoppingList secret = await h.repo.createShoppingList(name: 'Секретный список');
    await h.repo.startShoppingList(secret.id);
    await h.repo.deleteShoppingList(secret.id);
    expect(await h.repo.shoppingListById(secret.id), isNull);
    expect(await h.repo.getSetting(SettingKeys.activeShoppingListId), '');
    // Personal lists never appear in exports.
    final String personalJson =
        encodeExportBundle(await h.repo.buildPersonalBackupBundle());
    expect(personalJson, isNot(contains('Секретный список')));
  });

  test('merging manual products moves/merges shopping list lines', () async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Я', withFamily: false);
    final Product a = await h.repo.createManualProduct(name: 'Яблоки');
    final Product b = await h.repo.createManualProduct(name: 'Яблоки Гала');
    final ShoppingList list1 = await h.repo.createShoppingList(name: 'Список 1');
    final ShoppingList list2 = await h.repo.createShoppingList(name: 'Список 2');

    final ShoppingItem itemA = (await h.repo.addShoppingItem(
      listId: list1.id,
      productRef: a.ref,
      qtyNeeded: 2,
    )).item;
    await h.repo.setShoppingItemTaken(itemA.id, 1);
    await h.repo.addShoppingItem(listId: list1.id, productRef: b.ref, qtyNeeded: 1);
    await h.repo.addShoppingItem(listId: list2.id, productRef: b.ref, qtyNeeded: 4);

    await h.repo.mergeProducts(keepRef: a.ref, dropRef: b.ref);

    final List<ShoppingItem> merged1 = await h.repo.shoppingItemsForList(list1.id);
    expect(merged1, hasLength(1));
    expect(merged1.single.productRef, a.ref);
    expect(merged1.single.qtyNeeded, 3);
    expect(merged1.single.takenQty, 1);

    final List<ShoppingItem> merged2 = await h.repo.shoppingItemsForList(list2.id);
    expect(merged2.single.productRef, a.ref);
    expect(merged2.single.qtyNeeded, 4);
  });

  test('deleting a list cascades its items', () async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Я', withFamily: false);
    final Product p = await h.repo.createManualProduct(name: 'Хлеб');
    final ShoppingList list = await h.repo.createShoppingList(name: 'Хлеб');
    await h.repo.addShoppingItem(listId: list.id, productRef: p.ref);
    await h.repo.deleteShoppingList(list.id);
    expect(await h.repo.shoppingItemsForList(list.id), isEmpty);
    expect(await h.repo.watchShoppingItems().first, isEmpty);
    // The catalog product itself stays.
    expect(await h.repo.productByRef(p.ref), isNotNull);
  });
}
