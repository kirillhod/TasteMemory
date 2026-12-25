import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/db/app_database.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/features/shopping/presentation/shopping_list_screen.dart';

import '../../support/test_harness.dart';

void main() {
  setUpTestHarness();

  Future<void> finishShopping(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Завершить покупки'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Завершить'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
  }

  testWidgets('finish shopping opens post-purchase review: verdict + Try linkage (ADR-044)', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product bananas = await h.repo.createManualProduct(name: 'Бананы');
    final Product oranges = await h.repo.createManualProduct(name: 'Апельсины');
    final ShoppingList list = await h.repo.createShoppingList(name: 'Дом');
    final ShoppingItem bananaItem = (await h.repo.addShoppingItem(
      listId: list.id,
      productRef: bananas.ref,
      qtyNeeded: 1,
      unit: 'шт',
    ))
        .item;
    final ShoppingItem orangeItem = (await h.repo.addShoppingItem(
      listId: list.id,
      productRef: oranges.ref,
      qtyNeeded: 2,
      unit: 'шт',
    ))
        .item;
    // Existing verdict with stars/note must be preserved when changed in review.
    await h.repo.putVerdict(
      productRef: bananas.ref,
      space: Space.personal,
      value: VerdictValue.buy,
      stars: 4,
      note: 'спелые',
    );
    await h.repo.startShoppingList(list.id);
    await h.repo.setShoppingItemTaken(bananaItem.id, 1);
    await h.repo.setShoppingItemTaken(orangeItem.id, 2);

    await tester.pumpWidget(wrapApp(h, ShoppingListScreen(listId: list.id)));
    await settleDatabase(tester);

    await finishShopping(tester);
    expect(find.text('Покупки завершены'), findsOneWidget);
    expect(find.textContaining('Куплено позиций: 2'), findsOneWidget);

    // Change the existing verdict in the review: stars and note are kept.
    await tester.tap(
      find.byKey(ValueKey<String>('shoppingReviewVerdict-${bananas.ref}-never')),
    );
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    List<Verdict> verdicts = await repoVerdicts(tester, h);
    final Verdict bananaVerdict =
        verdicts.singleWhere((Verdict v) => v.productRef == bananas.ref);
    expect(bananaVerdict.value, VerdictValue.never);
    expect(bananaVerdict.stars, 4);
    expect(bananaVerdict.note, 'спелые');

    // Add to Try, then rate: putVerdict marks the pending Try entry done (S4 link).
    await tester.tap(
      find.byKey(ValueKey<String>('shoppingReviewTry-${oranges.ref}')),
    );
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    List<TryEntry> tryItems = await repoTryItems(tester, h);
    expect(
      tryItems.singleWhere((TryEntry e) => e.productRef == oranges.ref).status,
      TryStatus.pending,
    );
    expect(find.text('Уже в «Попробовать»'), findsOneWidget);

    await tester.tap(
      find.byKey(ValueKey<String>('shoppingReviewVerdict-${oranges.ref}-buy')),
    );
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    verdicts = await repoVerdicts(tester, h);
    final Verdict orangeVerdict =
        verdicts.singleWhere((Verdict v) => v.productRef == oranges.ref);
    expect(orangeVerdict.space, Space.personal);
    expect(orangeVerdict.value, VerdictValue.buy);
    tryItems = await repoTryItems(tester, h);
    expect(
      tryItems.singleWhere((TryEntry e) => e.productRef == oranges.ref).status,
      TryStatus.done,
    );

    // Done closes the review; the trip is finished and progress is reset.
    await tester.tap(find.widgetWithText(FilledButton, 'Готово'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Покупки завершены'), findsNothing);
    expect(find.text('Покупки не начаты'), findsOneWidget);
    await unmountApp(tester);
  });

  testWidgets('group-list post-purchase verdict is written into that group (ADR-044)', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: true);
    final GroupManifest group = await h.repo.createGroup(name: 'Семья');
    final Product cheese =
        await h.repo.quickAddProduct(gtin14: '05449000000996', name: 'Сыр');
    final ShoppingList list = await h.repo.createShoppingList(
      name: 'Пикник',
      space: Space.group,
    );
    final ShoppingItem item = (await h.repo.addShoppingItem(
      listId: list.id,
      productRef: cheese.ref,
      qtyNeeded: 1,
      unit: 'шт',
    ))
        .item;
    await h.repo.startShoppingList(list.id);
    await h.repo.setShoppingItemTaken(item.id, 1);

    await tester.pumpWidget(wrapApp(h, ShoppingListScreen(listId: list.id)));
    await settleDatabase(tester);
    await finishShopping(tester);
    expect(find.text('Покупки завершены'), findsOneWidget);

    await tester.tap(
      find.byKey(ValueKey<String>('shoppingReviewVerdict-${cheese.ref}-buy')),
    );
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    final List<VerdictRow> rows = await h.db.select(h.db.verdicts).get();
    expect(rows, hasLength(1));
    expect(rows.single.productRef, cheese.ref);
    expect(rows.single.space, Space.group);
    expect(rows.single.groupId, group.groupId);
    expect(rows.single.value, VerdictValue.buy);
    await unmountApp(tester);
  });
}
