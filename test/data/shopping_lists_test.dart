import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/data/setting_keys.dart';
import 'package:tastememory/core/data/tastememory_repository.dart';
import 'package:tastememory/core/db/app_database.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/export_format.dart';
import 'package:tastememory/core/sync_core/invite.dart';

import '../support/test_harness.dart';

/// Canonical dump of every stored shopping row (tombstones included, placement
/// group id normalized, local takenQty ignored) for convergence assertions.
Future<String> dumpShopping(TestHarness h) async {
  final List<String> lines = <String>[];
  for (final ShoppingListRow row in await h.db.select(h.db.shoppingLists).get()) {
    final ShoppingList list = ShoppingList(
      id: row.id,
      name: row.name,
      space: row.space,
      groupId: '',
      createdAt: row.createdAt.toUtc(),
      updatedAt: row.updatedAt.toUtc(),
      version: row.version,
      deleted: row.deleted,
    );
    lines.add('L:${canonicalJson(list.toJson())}');
  }
  for (final ShoppingItemRow row in await h.db.select(h.db.shoppingListItems).get()) {
    final ShoppingItem item = ShoppingItem(
      id: row.id,
      listId: row.listId,
      productRef: row.productRef,
      qtyNeeded: row.qtyNeeded,
      unit: row.unit,
      assigneeId: row.assigneeId,
      note: row.note,
      sortOrder: row.sortOrder,
      takenQty: row.takenQty,
      createdAt: row.createdAt.toUtc(),
      updatedAt: row.updatedAt.toUtc(),
      version: row.version,
      deleted: row.deleted,
    );
    lines.add('I:${canonicalJson(item.toJson())}');
  }
  lines.sort();
  return lines.join('\n');
}

void main() {
  setUpTestHarness();

  test('personal shopping lists: create/rename/delete, catalog + manual products, quantities, taken progress, start/finish reset', () async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Me', withFamily: false);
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
      unit: 'pcs',
    );
    expect(first.created, isTrue);
    final ShoppingAddResult second = await h.repo.addShoppingItem(
      listId: list.id,
      productRef: yogurt.ref,
      qtyNeeded: 2,
      unit: 'pcs',
    );
    expect(second.created, isFalse);
    expect(second.item.qtyNeeded, 3);

    // Manual product without a barcode is a catalog product with UUID ref.
    final ShoppingItem applesItem = (await h.repo.addShoppingItem(
      listId: list.id,
      productRef: apples.ref,
      qtyNeeded: 10,
      unit: 'pcs',
    )).item;
    expect(apples.gtin, isNull);
    expect(apples.ref, apples.localId);
    expect((await h.repo.productByRef(apples.ref))!.name, 'Яблоки Гала');
    expect(applesItem.qtyNeeded, 10);

    // Local taken progress is clamped to the needed quantity.
    ShoppingItem taken = await h.repo.setShoppingItemTaken(second.item.id, 2);
    expect(taken.takenQty, 2);
    expect(taken.isTaken, isFalse);
    expect(taken.remaining, 1);
    taken = await h.repo.setShoppingItemTaken(second.item.id, 99);
    expect(taken.takenQty, 3);
    expect(taken.isTaken, isTrue);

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

    // Start preserves existing local taken progress (resume, ADR-055), and
    // finish resets only this list; items stay forever.
    await h.repo.setShoppingItemTaken(applesItem.id, 1);
    await h.repo.startShoppingList(list.id);
    expect(await h.repo.getSetting(SettingKeys.activeShoppingListId), list.id);
    expect(await h.repo.activeShoppingListIds(), <String>[list.id]);
    List<ShoppingItem> started = await h.repo.shoppingItemsForList(list.id);
    expect(
      started.singleWhere((ShoppingItem item) => item.id == applesItem.id).takenQty,
      1,
    );

    await h.repo.setShoppingItemTaken(applesItem.id, 2);
    await h.repo.finishShoppingList(list.id);
    expect(await h.repo.getSetting(SettingKeys.activeShoppingListId), '');
    expect(await h.repo.activeShoppingListIds(), isEmpty);
    final List<ShoppingItem> reset = await h.repo.shoppingItemsForList(list.id);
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

  test('several active shopping lists keep independent taken progress (ADR-055)', () async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Me', withFamily: false);
    final Product bread = await h.repo.createManualProduct(name: 'Хлеб');
    final Product soap = await h.repo.createManualProduct(name: 'Мыло');
    final ShoppingList food = await h.repo.createShoppingList(name: 'Продукты');
    final ShoppingList gifts = await h.repo.createShoppingList(name: 'Подарки');
    final ShoppingItem breadItem = (await h.repo.addShoppingItem(
      listId: food.id,
      productRef: bread.ref,
      qtyNeeded: 2,
    ))
        .item;
    final ShoppingItem soapItem = (await h.repo.addShoppingItem(
      listId: gifts.id,
      productRef: soap.ref,
      qtyNeeded: 1,
    ))
        .item;

    // Store A: start food, take part of it, switch to gifts without finishing.
    await h.repo.startShoppingList(food.id);
    await h.repo.setShoppingItemTaken(breadItem.id, 1);
    await h.repo.startShoppingList(gifts.id);
    await h.repo.setShoppingItemTaken(soapItem.id, 1);
    expect(await h.repo.activeShoppingListIds(), <String>[food.id, gifts.id]);
    expect(await h.repo.getSetting(SettingKeys.activeShoppingListId), gifts.id);

    // Focus food again (as opening it does) and stop; progress of both survives.
    await h.repo.focusShoppingList(food.id);
    expect(await h.repo.getSetting(SettingKeys.activeShoppingListId), food.id);
    await h.repo.startShoppingList(food.id);
    List<ShoppingItem> foodItems = await h.repo.shoppingItemsForList(food.id);
    expect(foodItems.single.takenQty, 1);
    List<ShoppingItem> giftItems = await h.repo.shoppingItemsForList(gifts.id);
    expect(giftItems.single.takenQty, 1);

    // Finishing gifts resets and deactivates only gifts; food stays in progress.
    await h.repo.finishShoppingList(gifts.id);
    expect(await h.repo.activeShoppingListIds(), <String>[food.id]);
    expect(await h.repo.getSetting(SettingKeys.activeShoppingListId), food.id);
    expect((await h.repo.shoppingItemsForList(gifts.id)).single.takenQty, 0);
    expect((await h.repo.shoppingItemsForList(food.id)).single.takenQty, 1);

    // Deleting an active list drops only its active entry.
    await h.repo.deleteShoppingList(food.id);
    expect(await h.repo.activeShoppingListIds(), isEmpty);
    expect(await h.repo.getSetting(SettingKeys.activeShoppingListId), '');
  });

  test('legacy single active shopping list setting is read as a one-list set', () async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Me', withFamily: false);
    final ShoppingList list = await h.repo.createShoppingList(name: 'Старый');
    await h.repo.setSetting(SettingKeys.activeShoppingListId, list.id);
    expect(await h.repo.activeShoppingListIds(), <String>[list.id]);

    // A broken non-list value for the new key also falls back to the legacy id.
    await h.repo.setSetting(SettingKeys.activeShoppingListIds, '{broken');
    expect(await h.repo.activeShoppingListIds(), <String>[list.id]);
    await h.repo.setSetting(SettingKeys.activeShoppingListIds, '"not-a-list"');
    expect(await h.repo.activeShoppingListIds(), <String>[list.id]);
  });

  test('merging manual products moves/merges shopping list lines', () async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Me', withFamily: false);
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
    await h.onboard(name: 'Me', withFamily: false);
    final Product p = await h.repo.createManualProduct(name: 'Хлеб');
    final ShoppingList list = await h.repo.createShoppingList(name: 'Хлеб');
    await h.repo.addShoppingItem(listId: list.id, productRef: p.ref);
    await h.repo.deleteShoppingList(list.id);
    expect(await h.repo.shoppingItemsForList(list.id), isEmpty);
    expect(await h.repo.watchShoppingItems().first, isEmpty);
    // The catalog product itself stays.
    expect(await h.repo.productByRef(p.ref), isNotNull);
  });

  test('group lists travel in group/author bundles; personal lists never leak (ADR-040)', () async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Алиса', withFamily: true);
    final GroupManifest group = await h.repo.createGroup(name: 'Семья');
    final Product yogurt =
        await h.repo.quickAddProduct(gtin14: '04605825007430', name: 'Йогурт');
    final Product apples = await h.repo.createManualProduct(name: 'Яблоки Гала');
    final ShoppingList personal =
        await h.repo.createShoppingList(name: 'Личный список');
    final ShoppingList groupList = await h.repo.createShoppingList(
      name: 'Групповой список',
      space: Space.group,
    );
    expect(groupList.groupId, group.groupId);
    final String me = await h.myId();
    await h.repo.addShoppingItem(
      listId: groupList.id,
      productRef: yogurt.ref,
      qtyNeeded: 2,
      unit: 'pcs',
    );
    final ShoppingItem appleItem = (await h.repo.addShoppingItem(
      listId: groupList.id,
      productRef: apples.ref,
      qtyNeeded: 3,
      unit: 'кг',
      assigneeId: me,
      note: 'Сорт Гала',
    ))
        .item;
    await h.repo.addShoppingItem(listId: personal.id, productRef: yogurt.ref);
    await h.repo.setShoppingItemTaken(appleItem.id, 1);

    final ExportBundle bundle = await h.repo.buildGroupExportBundle();
    expect(bundle.shoppingLists.map((ShoppingList l) => l.id), <String>[groupList.id]);
    expect(bundle.shoppingItems, hasLength(2));
    // Products referenced only by group list lines travel with the bundle,
    // including manual products without a barcode.
    expect(
      bundle.products.map((Product p) => p.ref),
      containsAll(<String>[yogurt.ref, apples.ref]),
    );
    final String json = encodeExportBundle(bundle);
    expect(json, contains('Групповой список'));
    expect(json, isNot(contains('Личный список')));
    expect(json, isNot(contains('taken_qty')));
    final ShoppingItem appleJson = bundle.shoppingItems
        .singleWhere((ShoppingItem i) => i.productRef == apples.ref);
    expect(appleJson.assigneeId, me);
    expect(appleJson.note, 'Сорт Гала');

    // Author/LAN bundles carry the same collaborative group lists.
    final ExportBundle author = await h.repo.buildAuthorExportBundle();
    expect(author.shoppingLists.map((ShoppingList l) => l.id), <String>[groupList.id]);
    expect(author.shoppingItems, hasLength(2));

    // Personal backup never carries any shopping list.
    final String personalJson =
        encodeExportBundle(await h.repo.buildPersonalBackupBundle());
    expect(personalJson, isNot(contains('Групповой список')));
    expect(personalJson, isNot(contains('Личный список')));
  });

  test('group list/line deletion keeps tombstones; personal deletion stays physical', () async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Алиса', withFamily: true);
    await h.repo.createGroup(name: 'Семья');
    final Product yogurt =
        await h.repo.quickAddProduct(gtin14: '04605825007430', name: 'Йогурт');

    // Personal list: physical delete as before.
    final ShoppingList personal = await h.repo.createShoppingList(name: 'Личный');
    await h.repo.addShoppingItem(listId: personal.id, productRef: yogurt.ref);
    await h.repo.deleteShoppingList(personal.id);
    expect(await h.db.select(h.db.shoppingLists).get(), isEmpty);
    expect(await h.db.select(h.db.shoppingListItems).get(), isEmpty);

    // Group list: list and line tombstones with bumped versions.
    final ShoppingList groupList = await h.repo.createShoppingList(
      name: 'Групповой',
      space: Space.group,
    );
    final ShoppingItem line = (await h.repo.addShoppingItem(
      listId: groupList.id,
      productRef: yogurt.ref,
      qtyNeeded: 2,
    ))
        .item;
    await h.repo.removeShoppingItem(line.id);
    expect(await h.repo.shoppingItemsForList(groupList.id), isEmpty);
    expect(await h.repo.shoppingItemForProduct(groupList.id, yogurt.ref), isNull);
    ShoppingItemRow itemRow = await h.db.select(h.db.shoppingListItems).getSingle();
    expect(itemRow.deleted, isTrue);
    expect(itemRow.version, 2);

    // Re-adding the product resurrects the same tombstone row with version+1.
    final ShoppingAddResult revived = await h.repo.addShoppingItem(
      listId: groupList.id,
      productRef: yogurt.ref,
      qtyNeeded: 4,
    );
    expect(revived.created, isFalse);
    expect(revived.item.id, line.id);
    expect(revived.item.deleted, isFalse);
    expect(revived.item.version, 3);
    expect(revived.item.qtyNeeded, 4);

    // Deleting a group list tombstones both the list and its lines.
    await h.repo.startShoppingList(groupList.id);
    await h.repo.deleteShoppingList(groupList.id);
    expect(await h.repo.shoppingListById(groupList.id), isNull);
    expect(await h.repo.watchShoppingLists(space: Space.group).first, isEmpty);
    expect(await h.repo.watchShoppingItems().first, isEmpty);
    final ShoppingListRow listRow = await h.db.select(h.db.shoppingLists).getSingle();
    expect(listRow.deleted, isTrue);
    expect(listRow.version, 2);
    itemRow = await h.db.select(h.db.shoppingListItems).getSingle();
    expect(itemRow.deleted, isTrue);
    expect(itemRow.version, 4);
    expect(await h.repo.getSetting(SettingKeys.activeShoppingListId), '');
  });

  test('two devices merge offline edits of group lists; tombstones sync; takenQty stays local (ADR-040)', () async {
    final TestHarness alice = TestHarness();
    final TestHarness bob = TestHarness();
    addTearDown(alice.close);
    addTearDown(bob.close);
    await alice.onboard(name: 'Алиса', withFamily: true);
    await bob.onboard(name: 'Боб', withFamily: true);
    await alice.repo.createGroup(name: 'Семья Алисы');
    await bob.repo.createGroup(name: 'Семья Боба');

    const String cheeseGtin = '05449000000996';
    const String milkGtin = '04610003252786';
    final Product yogurt = await alice.repo.quickAddProduct(
      gtin14: '04605825007430',
      name: 'Йогурт',
    );
    final Product cheese =
        await alice.repo.quickAddProduct(gtin14: cheeseGtin, name: 'Сыр');
    final ShoppingList list = await alice.repo.createShoppingList(
      name: 'Выходные',
      space: Space.group,
    );
    final ShoppingItem yogurtItem = (await alice.repo.addShoppingItem(
      listId: list.id,
      productRef: yogurt.ref,
      qtyNeeded: 2,
    ))
        .item;
    await alice.repo.addShoppingItem(
      listId: list.id,
      productRef: cheese.ref,
      qtyNeeded: 1,
    );

    // Initial sync Alice -> Bob brings the group list, lines and products.
    final ExportBundle initial = await alice.repo.buildGroupExportBundle();
    final ImportPreview preview = await bob.repo.previewImportBundle(initial);
    expect(preview.newShoppingLists, 1);
    expect(preview.newShoppingItems, 2);
    await bob.repo.importBundle(initial);
    expect(
      (await bob.repo.watchShoppingLists(space: Space.group).first).single.name,
      'Выходные',
    );
    List<ShoppingItem> bobItems = await bob.repo.shoppingItemsForList(list.id);
    expect(
      bobItems.map((ShoppingItem i) => i.productRef),
      containsAll(<String>[yogurt.ref, cheese.ref]),
    );
    expect(bobItems.every((ShoppingItem i) => i.takenQty == 0), isTrue);

    // Offline edits on both devices. Bob creates the same catalog product
    // independently and adds it to the same list (different line UUIDs).
    final Product bobMilk = await bob.repo.quickAddProduct(
      gtin14: milkGtin,
      name: 'Молоко',
    );
    final Product aliceMilk = await alice.repo.quickAddProduct(
      gtin14: milkGtin,
      name: 'Молоко',
    );
    expect(bobMilk.ref, aliceMilk.ref);

    await alice.repo.renameShoppingList(list.id, 'Пикник');
    await alice.repo.removeShoppingItem(yogurtItem.id);
    final ShoppingItem aliceCheese =
        (await alice.repo.shoppingItemForProduct(list.id, cheese.ref))!;
    await alice.repo.updateShoppingItem(id: aliceCheese.id, qtyNeeded: 3);
    final Product apples = await alice.repo.createManualProduct(name: 'Яблоки Гала');
    await alice.repo.addShoppingItem(
      listId: list.id,
      productRef: apples.ref,
      qtyNeeded: 2,
      unit: 'pcs',
    );
    await alice.repo.addShoppingItem(
      listId: list.id,
      productRef: aliceMilk.ref,
      qtyNeeded: 2,
    );

    // Bob: local taken progress, re-add of the yogurt line (tie with Alice's
    // tombstone at version 2), quantity bump of cheese, independent milk line.
    final ShoppingItem bobCheese =
        (await bob.repo.shoppingItemForProduct(list.id, cheese.ref))!;
    await bob.repo.addShoppingItem(
      listId: list.id,
      productRef: cheese.ref,
      qtyNeeded: 1,
    );
    await bob.repo.setShoppingItemTaken(bobCheese.id, 1);
    await bob.repo.addShoppingItem(
      listId: list.id,
      productRef: yogurt.ref,
      qtyNeeded: 2,
    );
    await bob.repo.addShoppingItem(
      listId: list.id,
      productRef: bobMilk.ref,
      qtyNeeded: 5,
    );
    bobItems = await bob.repo.shoppingItemsForList(list.id);
    expect(bobItems.singleWhere((ShoppingItem i) => i.productRef == cheese.ref).qtyNeeded, 2);

    final ExportBundle aliceBundle = await alice.repo.buildGroupExportBundle();
    final ExportBundle bobBundle = await bob.repo.buildGroupExportBundle();
    await bob.repo.importBundle(aliceBundle);
    await alice.repo.importBundle(bobBundle);

    // Both devices converge to identical planned state.
    expect(await dumpShopping(alice), await dumpShopping(bob));
    for (final TestHarness h in <TestHarness>[alice, bob]) {
      final List<ShoppingList> lists =
          await h.repo.watchShoppingLists(space: Space.group).first;
      expect(lists.single.name, 'Пикник');
      final List<ShoppingItem> items = await h.repo.shoppingItemsForList(list.id);
      final Map<String, int> needed = <String, int>{
        for (final ShoppingItem i in items) i.productRef: i.qtyNeeded,
      };
      // Removed line stays removed; cheese winner is qty 3; one milk line
      // (concurrent adds collapse to the same list+product line).
      expect(needed.containsKey(yogurt.ref), isFalse);
      expect(needed[cheese.ref], 3);
      expect(needed[apples.ref], 2);
      expect(needed[milkGtin], isNotNull);
      expect(items.where((ShoppingItem i) => i.productRef == milkGtin), hasLength(1));
      expect(
        (await h.repo.watchShoppingLists(space: Space.personal).first),
        isEmpty,
      );
    }
    // Local taken progress is never transferred/overwritten by imports; it is
    // preserved on the device where it was made (and clamped to the new qty).
    expect(
      (await bob.repo.shoppingItemForProduct(list.id, cheese.ref))!.takenQty,
      1,
    );
    expect(
      (await alice.repo.shoppingItemForProduct(list.id, cheese.ref))!.takenQty,
      0,
    );

    // Re-importing the same bundle is a no-op for preview and import.
    final ImportPreview again = await alice.repo.previewImportBundle(bobBundle);
    expect(again.newShoppingLists, 0);
    expect(again.updatedShoppingLists, 0);
    expect(again.newShoppingItems, 0);
    expect(again.updatedShoppingItems, 0);
    final String before = await dumpShopping(alice);
    final ImportResult result = await alice.repo.importBundle(bobBundle);
    expect(result.shoppingListsChanged, 0);
    expect(result.shoppingItemsChanged, 0);
    expect(await dumpShopping(alice), before);
  });

  test('viewer cannot write group shopping lists; personal lists still work (ADR-029/040)', () async {
    final TestHarness alice = TestHarness();
    final TestHarness bob = TestHarness();
    addTearDown(alice.close);
    addTearDown(bob.close);
    await alice.onboard(name: 'Алиса', withFamily: true);
    final GroupManifest group = await alice.repo.createGroup(name: 'Семья');
    await bob.onboard(name: 'Боб');
    await bob.repo.joinGroup(Invite.fromManifest(group));
    final String bobId = (await bob.repo.myProfile())!.id;
    // Exchange author bundles: Alice learns Bob is an editor.
    await alice.repo.importBundle(await bob.repo.buildAuthorExportBundle());

    final Product p =
        await alice.repo.quickAddProduct(gtin14: '04605825007430', name: 'Йогурт');
    final ShoppingList list = await alice.repo.createShoppingList(
      name: 'Семья',
      space: Space.group,
    );
    final ShoppingItem item = (await alice.repo.addShoppingItem(
      listId: list.id,
      productRef: p.ref,
      qtyNeeded: 1,
    ))
        .item;
    // Bob receives the group list, its line and the product metadata.
    await bob.repo.importBundle(await alice.repo.buildGroupExportBundle());

    // Owner demotes Bob to viewer and Bob syncs the manifest.
    alice.setClock(DateTime.utc(2026, 12, 25, 13));
    await alice.repo.updateMemberRole(memberId: bobId, role: MemberRole.viewer);
    await bob.repo.importBundle(await alice.repo.buildAuthorExportBundle());
    expect((await bob.repo.readManifest())!.memberById(bobId)!.role, MemberRole.viewer);

    await expectLater(bob.repo.renameShoppingList(list.id, 'Новое'), throwsStateError);
    await expectLater(
      bob.repo.addShoppingItem(listId: list.id, productRef: p.ref, qtyNeeded: 1),
      throwsStateError,
    );
    await expectLater(
      bob.repo.updateShoppingItem(id: item.id, qtyNeeded: 3),
      throwsStateError,
    );
    await expectLater(bob.repo.removeShoppingItem(item.id), throwsStateError);
    await expectLater(bob.repo.deleteShoppingList(list.id), throwsStateError);
    await expectLater(
      bob.repo.createShoppingList(name: 'Ещё', space: Space.group),
      throwsStateError,
    );
    // A read-only group forbids all shopping edits for a viewer, including
    // starting a trip and local taken progress (ADR-077).
    await expectLater(bob.repo.startShoppingList(list.id), throwsStateError);
    await expectLater(bob.repo.setShoppingItemTaken(item.id, 1), throwsStateError);
    expect(
      (await bob.repo.shoppingItemForProduct(list.id, p.ref))!.takenQty,
      0,
    );
    // Personal lists stay fully editable in Personal for a viewer.
    final ShoppingList personal = await bob.repo.createShoppingList(name: 'Личный');
    await bob.repo.renameShoppingList(personal.id, 'Личный 2');
    expect((await bob.repo.shoppingListById(personal.id))!.name, 'Личный 2');
  });

  test('removeGroupFromDevice drops group lists and keeps personal lists', () async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Алиса', withFamily: true);
    final GroupManifest group = await h.repo.createGroup(name: 'Семья');
    final Product p = await h.repo.createManualProduct(name: 'Хлеб');
    final ShoppingList personal = await h.repo.createShoppingList(name: 'Личный');
    await h.repo.addShoppingItem(listId: personal.id, productRef: p.ref);
    final ShoppingList groupList = await h.repo.createShoppingList(
      name: 'Групповой',
      space: Space.group,
    );
    await h.repo.addShoppingItem(listId: groupList.id, productRef: p.ref);
    await h.repo.startShoppingList(groupList.id);

    await h.repo.removeGroupFromDevice(group.groupId);

    expect(await h.repo.shoppingListById(groupList.id), isNull);
    expect(await h.repo.shoppingListById(personal.id), isNotNull);
    expect(await h.repo.shoppingItemsForList(personal.id), hasLength(1));
    expect(await h.repo.getSetting(SettingKeys.activeShoppingListId), '');
    final List<ShoppingListRow> listRows = await h.db.select(h.db.shoppingLists).get();
    expect(listRows.map((ShoppingListRow r) => r.id), <String>[personal.id]);
    final List<ShoppingItemRow> itemRows = await h.db.select(h.db.shoppingListItems).get();
    expect(itemRows.map((ShoppingItemRow r) => r.listId), <String>[personal.id]);
  });
}
