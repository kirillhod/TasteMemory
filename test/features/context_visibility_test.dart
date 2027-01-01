import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/features/shopping/presentation/shopping_list_screen.dart';

import '../support/test_harness.dart';

void main() {
  setUpAll(setUpTestHarness);

  testWidgets('shopping add sheet only offers products visible in the active group', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Me', withFamily: true);

    final GroupManifest groupA = await h.repo.createGroup(name: 'Group A');
    await h.repo.createManualProduct(name: 'Visible A');
    final GroupManifest groupB = await h.repo.createGroup(name: 'Group B', createNew: true);
    await h.repo.createManualProduct(name: 'Secret B');
    expect(groupB.groupId, isNot(groupA.groupId));

    await h.repo.setActiveGroup(groupA.groupId);
    await h.repo.setActiveSpace(Space.group);
    final ShoppingList list = await h.repo.createShoppingList(
      name: 'Trip',
      space: Space.group,
      groupId: groupA.groupId,
    );

    await tester.pumpWidget(wrapApp(h, ShoppingListScreen(listId: list.id)));
    await settleDatabase(tester);
    await tester.tap(find.text('Add item'));
    await tester.pumpAndSettle();

    expect(find.text('Visible A'), findsOneWidget);
    expect(find.text('Secret B'), findsNothing);
    await unmountApp(tester);
  });
}
