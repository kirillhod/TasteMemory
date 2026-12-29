import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/models/models.dart';

import '../support/test_harness.dart';

void main() {
  setUpAll(setUpTestHarness);

  test('putVerdictsForProducts keeps stars/note, bumps versions and clears try', () async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product p1 = await h.repo.createManualProduct(name: 'Alpha');
    final Product p2 = await h.repo.createManualProduct(name: 'Beta');
    final Product p3 = await h.repo.createManualProduct(name: 'Gamma');
    final Verdict first = await h.repo.putVerdict(
      productRef: p1.ref,
      space: Space.personal,
      value: VerdictValue.buy,
      stars: 4,
      note: 'любимый',
    );
    await h.repo.addTryItem(p2.ref);
    await h.repo.addTryItem(p3.ref);
    final int written = await h.repo.putVerdictsForProducts(
      <String>[p1.ref, p2.ref, p1.ref],
      space: Space.personal,
      value: VerdictValue.never,
    );
    expect(written, 2);
    final List<Verdict> verdicts = await h.repo.watchVerdicts().first;
    final Verdict v1 = verdicts.firstWhere((Verdict v) => v.productRef == p1.ref);
    expect(v1.value, VerdictValue.never);
    expect(v1.stars, 4);
    expect(v1.note, 'любимый');
    expect(v1.version, greaterThan(first.version));
    final Verdict v2 = verdicts.firstWhere((Verdict v) => v.productRef == p2.ref);
    expect(v2.value, VerdictValue.never);
    expect(v2.stars, isNull);
    expect(v2.note, isNull);
    final List<TryEntry> tryItems = await h.repo.watchTryItems().first;
    expect(
      tryItems.firstWhere((TryEntry t) => t.productRef == p2.ref).status,
      TryStatus.done,
    );
    expect(
      tryItems.firstWhere((TryEntry t) => t.productRef == p3.ref).status,
      TryStatus.pending,
    );
  });

  test('addTryItems adds pending entries and preserves existing pending date', () async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    h.clock = () => DateTime.utc(2026, 1, 1, 10);
    final Product p1 = await h.repo.createManualProduct(name: 'Alpha');
    final Product p2 = await h.repo.createManualProduct(name: 'Beta');
    await h.repo.addTryItem(p1.ref);
    final DateTime firstAdded = (await h.repo.watchTryItems().first).single.addedAt;
    h.clock = () => DateTime.utc(2026, 1, 2, 10);
    final int added = await h.repo.addTryItems(<String>[p1.ref, p2.ref, p1.ref]);
    expect(added, 1);
    final List<TryEntry> entries = await h.repo.watchTryItems().first;
    expect(entries, hasLength(2));
    expect(
      entries.firstWhere((TryEntry t) => t.productRef == p1.ref).addedAt,
      firstAdded,
    );
    expect(entries.firstWhere((TryEntry t) => t.productRef == p2.ref).status, TryStatus.pending);
  });

  test('deleteProductsInContext batches both spaces and ignores unknown refs', () async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: true);
    final GroupManifest group = await h.repo.createGroup(name: 'Семья');
    final Product p1 = await h.repo.quickAddProduct(gtin14: '04605825007430', name: 'Йогурт');
    final Product p2 = await h.repo.quickAddProduct(gtin14: '04607003121549', name: 'Кефир');
    await h.repo.putVerdict(productRef: p1.ref, space: Space.personal, value: VerdictValue.buy);
    await h.repo.putVerdict(productRef: p2.ref, space: Space.personal, value: VerdictValue.buy);
    await h.repo.putVerdict(productRef: p1.ref, space: Space.group, value: VerdictValue.never);
    await h.repo.putVerdict(productRef: p2.ref, space: Space.group, value: VerdictValue.never);
    await h.repo.addTryItem(p1.ref);
    final ShoppingList personalList = await h.repo.createShoppingList(name: 'Личный');
    final ShoppingList groupList = await h.repo.createShoppingList(
      name: 'Групповой',
      space: Space.group,
    );
    await h.repo.addShoppingItem(listId: personalList.id, productRef: p1.ref, qtyNeeded: 1, unit: 'pcs');
    await h.repo.addShoppingItem(listId: groupList.id, productRef: p1.ref, qtyNeeded: 1, unit: 'pcs');
    final int personalDeleted = await h.repo.deleteProductsInContext(
      <String>[p1.ref, p2.ref, 'missing'],
      space: Space.personal,
    );
    expect(personalDeleted, 2);
    expect(await h.repo.productByRef(p1.ref), isNotNull);
    expect(await h.repo.shoppingItemsForList(personalList.id), isEmpty);
    expect(await h.repo.shoppingItemsForList(groupList.id), hasLength(1));
    expect(await h.repo.watchTryItems().first, isEmpty);
    final List<Verdict> afterPersonal = await h.repo.watchVerdicts().first;
    expect(
      afterPersonal.where((Verdict v) => v.space == Space.personal),
      isEmpty,
    );
    expect(afterPersonal.where((Verdict v) => v.space == Space.group), hasLength(2));

    final int groupDeleted = await h.repo.deleteProductsInContext(
      <String>[p1.ref, p2.ref],
      space: Space.group,
      groupId: group.groupId,
    );
    expect(groupDeleted, 2);
    expect(await h.repo.productByRef(p1.ref), isNull);
    expect(await h.repo.productByRef(p2.ref), isNull);
    expect(await h.repo.watchVerdicts().first, isEmpty);
    expect(await h.repo.shoppingItemsForList(groupList.id), isEmpty);
    expect(await h.repo.deleteProductsInContext(<String>[], space: Space.personal), 0);
  });
}
