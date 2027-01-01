import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/features/shopping/presentation/shopping_list_screen.dart';

import '../support/test_harness.dart';

void main() {
  setUpAll(setUpTestHarness);

  testWidgets('rapid plus taps on a planned item add every increment', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product oranges = await h.repo.createManualProduct(name: 'Oranges');
    final ShoppingList list = await h.repo.createShoppingList(name: 'Trip');
    await h.repo.addShoppingItem(listId: list.id, productRef: oranges.ref, qtyNeeded: 1);

    await tester.pumpWidget(wrapApp(h, ShoppingListScreen(listId: list.id)));
    await settleDatabase(tester);
    final Finder plus = find.descendant(
      of: find.ancestor(of: find.text('Oranges'), matching: find.byType(Card)),
      matching: find.byIcon(Icons.add_circle_outline),
    );
    await tester.tap(plus);
    await tester.tap(plus);
    await settleDatabase(tester);

    final List<ShoppingItem> items =
        await tester.runAsync(() => h.repo.shoppingItemsForList(list.id)) ?? <ShoppingItem>[];
    expect(items.single.qtyNeeded, 3);
    await unmountApp(tester);
  });
}
