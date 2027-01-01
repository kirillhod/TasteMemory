import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/invite.dart';
import 'package:tastememory/features/catalog/presentation/catalog_page.dart';
import 'package:tastememory/features/group/group_page.dart';
import 'package:tastememory/features/group/group_profile_screen.dart';
import 'package:tastememory/features/group/groups_screen.dart';
import 'package:tastememory/features/settings/settings_screen.dart';
import 'package:tastememory/features/shopping/presentation/shopping_list_screen.dart';
import 'package:tastememory/features/verdict/presentation/product_card_screen.dart';

import '../support/test_harness.dart';

class _Fixture {
  _Fixture(this.alice, this.bob, this.group, this.product, this.list);

  final TestHarness alice;
  final TestHarness bob;
  final GroupManifest group;
  final Product product;
  final ShoppingList list;
}

Future<_Fixture> _viewerFixture() async {
  final TestHarness alice = TestHarness();
  addTearDown(alice.close);
  await alice.onboard(name: 'Alice', withFamily: true);
  final GroupManifest group = await alice.repo.createGroup(name: 'Family');
  // Fallback-style name triggers the "No name yet" rename prompt on the card.
  final Product product = await alice.repo.createManualProduct(name: 'Product 1234');
  final ShoppingList list = await alice.repo.createShoppingList(
    name: 'Groceries',
    space: Space.group,
    groupId: group.groupId,
  );
  await alice.repo.addShoppingItem(listId: list.id, productRef: product.ref);

  final TestHarness bob = TestHarness();
  addTearDown(bob.close);
  await bob.onboard(name: 'Bob');
  await bob.repo.joinGroup(Invite.fromManifest(group));
  final String bobId = (await bob.repo.myProfile())!.id;
  await alice.repo.importBundle(await bob.repo.buildAuthorExportBundle());
  await alice.repo.updateMemberRole(memberId: bobId, role: MemberRole.viewer);
  await bob.repo.importBundle(await alice.repo.buildGroupExportBundle(groupId: group.groupId));
  return _Fixture(alice, bob, group, product, list);
}

void main() {
  setUpAll(setUpTestHarness);

  testWidgets('viewer has no group profile edit entry points', (WidgetTester tester) async {
    useTallViewport(tester);
    final _Fixture f = await _viewerFixture();

    await tester.pumpWidget(wrapApp(f.bob, const GroupPage()));
    await settleDatabase(tester);
    expect(find.byTooltip('Edit group'), findsNothing);
    expect(find.text('Leave group'), findsOneWidget);

    await tester.pumpWidget(wrapApp(f.bob, const GroupsScreen()));
    await settleDatabase(tester);
    await tester.tap(find.byIcon(Icons.more_vert).first);
    await tester.pumpAndSettle();
    expect(find.text('Edit group'), findsNothing);
    expect(find.text('Leave group'), findsOneWidget);
    await tester.tapAt(const Offset(1, 1));
    await tester.pumpAndSettle();

    await tester.pumpWidget(wrapApp(f.bob, const SettingsScreen()));
    await settleDatabase(tester);
    expect(find.text('Save group'), findsNothing);
    expect(find.text('Group name'), findsNothing);

    await unmountApp(tester);
  });

  testWidgets('viewer catalog rows have no swipe delete affordance', (WidgetTester tester) async {
    useTallViewport(tester);
    final _Fixture f = await _viewerFixture();

    await tester.pumpWidget(wrapApp(f.bob, const CatalogPage()));
    await settleDatabase(tester);
    expect(find.text('Product 1234'), findsOneWidget);
    expect(find.byType(Dismissible), findsNothing);

    await unmountApp(tester);
  });

  testWidgets('owner can still swipe delete a catalog row', (WidgetTester tester) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Me', withFamily: true);
    await h.repo.createGroup(name: 'Family');
    await h.repo.createManualProduct(name: 'Milk');
    await tester.pumpWidget(wrapApp(h, const CatalogPage()));
    await settleDatabase(tester);

    expect(find.byType(Dismissible), findsOneWidget);
    await tester.drag(find.text('Milk'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delete product?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Milk'), findsNothing);
    expect(find.text('Product deleted'), findsOneWidget);
    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('viewer group profile screen is read-only when opened directly', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final _Fixture f = await _viewerFixture();

    await tester.pumpWidget(
      wrapApp(f.bob, GroupProfileScreen(groupId: f.group.groupId)),
    );
    await settleDatabase(tester);
    expect(find.textContaining('Family'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Save group'), findsNothing);

    await unmountApp(tester);
  });

  testWidgets('viewer product card hides merge and rename actions', (WidgetTester tester) async {
    useTallViewport(tester);
    final _Fixture f = await _viewerFixture();

    await tester.pumpWidget(wrapApp(f.bob, ProductCardScreen(productRef: f.product.ref)));
    await settleDatabase(tester);
    expect(find.text('Product 1234'), findsOneWidget);
    expect(find.text('Add a name'), findsNothing);

    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    expect(find.textContaining('Merge'), findsNothing);
    expect(find.textContaining('Share product card'), findsOneWidget);

    await unmountApp(tester);
  });

  testWidgets('viewer shopping item sheet is read-only', (WidgetTester tester) async {
    useTallViewport(tester);
    final _Fixture f = await _viewerFixture();

    await tester.pumpWidget(
      wrapApp(f.bob, ShoppingListScreen(listId: f.list.id)),
    );
    await settleDatabase(tester);
    await tester.tap(find.text('Product 1234'));
    await tester.pumpAndSettle();
    expect(find.text('Save'), findsNothing);
    expect(find.text('Remove from list'), findsNothing);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Open product card'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);

    await unmountApp(tester);
  });
}
