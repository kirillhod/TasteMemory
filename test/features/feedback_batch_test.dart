import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tastememory/core/barcode/code_resolver.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/providers.dart';
import 'package:tastememory/features/catalog/presentation/catalog_page.dart';
import 'package:tastememory/features/group/groups_screen.dart';
import 'package:tastememory/features/group/widgets/context_switcher.dart';
import 'package:tastememory/features/scanner/presentation/unknown_product_screen.dart';

import '../support/test_harness.dart';

void main() {
  setUpAll(setUpTestHarness);

  testWidgets('a product created without a verdict stays in its own context only (ADR-072)', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    await h.repo.setActiveSpace(Space.personal);
    await h.repo.quickAddProduct(gtin14: '04605825007430', name: 'Личный товар');

    final GroupManifest groupA = await h.repo.createGroup(name: 'Группа A');
    await h.repo.quickAddProduct(gtin14: '05449000000996', name: 'Товар группы A');

    await h.repo.createGroup(name: 'Группа B', createNew: true);
    await tester.pumpWidget(wrapApp(h, const CatalogPage()));
    await settleDatabase(tester);

    // New empty group B shows neither the personal nor the group A product.
    expect(find.text('Личный товар'), findsNothing);
    expect(find.text('Товар группы A'), findsNothing);

    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(CatalogPage)),
    );
    await h.repo.setActiveGroup(groupA.groupId);
    await settleDatabase(tester);
    expect(container.read(activeGroupIdProvider), groupA.groupId);
    expect(find.text('Товар группы A'), findsOneWidget);
    expect(find.text('Личный товар'), findsNothing);

    await unmountApp(tester);
  });

  testWidgets('catalog row swipe deletes the product after confirmation', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    await h.repo.setActiveSpace(Space.personal);
    final Product product =
        await h.repo.quickAddProduct(gtin14: '04605825007430', name: 'Йогурт');

    await tester.pumpWidget(wrapApp(h, const CatalogPage()));
    await settleDatabase(tester);
    expect(find.text('Йогурт'), findsOneWidget);

    await tester.drag(find.text('Йогурт'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delete product?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);

    expect(await h.repo.productByRef(product.ref), isNull);
    expect(find.text('Йогурт'), findsNothing);
    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('creating an unknown product while a shopping trip is active adds it as taken', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    await h.repo.setActiveSpace(Space.personal);
    final ShoppingList list = await h.repo.createShoppingList(name: 'Дом');
    await h.repo.startShoppingList(list.id);

    await tester.pumpWidget(
      wrapApp(
        h,
        const UnknownProductScreen(
          code: GtinProductCode('04605825007430', sourceFormat: BarcodeFormat.ean13),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    await tester.enterText(find.byType(TextField), 'Новый йогурт');
    await tester.tap(find.text('Add product'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);

    final ShoppingItem? item =
        await h.repo.shoppingItemForProduct(list.id, '04605825007430');
    expect(item, isNotNull);
    expect(item!.takenQty, 1);
    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('leaving the active group switches to Personal and shows the read-only banner', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: true);
    final GroupManifest group = await h.repo.createGroup(name: 'Семья');

    await tester.pumpWidget(wrapApp(h, const GroupsScreen()));
    await settleDatabase(tester);
    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(GroupsScreen)),
    );

    await tester.tap(find.descendant(
      of: find.widgetWithText(Card, 'Семья'),
      matching: find.byIcon(Icons.more_vert),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave group'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Leave'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);

    expect(container.read(activeSpaceProvider), Space.personal);
    expect(container.read(activeGroupIdProvider), group.groupId);
    await drainSnackBars(tester);

    // Selecting the archived group shows the persistent read-only banner.
    container.read(spaceSelectionProvider.notifier).select(Space.group);
    await tester.pumpWidget(wrapApp(h, const CatalogPage()));
    await settleDatabase(tester);
    expect(
      find.text('You left the group — data is read-only'),
      findsOneWidget,
    );
    expect(find.text('Rejoin group'), findsOneWidget);
    expect(find.text('Remove from device'), findsOneWidget);

    // The context chooser marks the left group as archived/read-only too.
    await tester.tap(find.byType(GroupContextSwitcher));
    await tester.pumpAndSettle();
    expect(find.text('Archive'), findsOneWidget);
    expect(find.textContaining('read-only'), findsWidgets);
    expect(find.byIcon(Icons.lock_outline), findsWidgets);

    await unmountApp(tester);
  });

  testWidgets('pressing Enter in the unknown product name does not create it', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);

    await tester.pumpWidget(
      wrapApp(
        h,
        const UnknownProductScreen(
          code: GtinProductCode('04605825007430', sourceFormat: BarcodeFormat.ean13),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'New product');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await settleDatabase(tester);

    expect(await h.repo.productByRef('04605825007430'), isNull);
    expect(find.byType(UnknownProductScreen), findsOneWidget);

    await unmountApp(tester);
  });

  testWidgets('unknown product screen shows and changes the target context', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: true);
    await h.repo.createGroup(name: 'Семья');
    await h.repo.setActiveSpace(Space.personal);

    await tester.pumpWidget(
      wrapApp(
        h,
        const UnknownProductScreen(
          code: GtinProductCode('04605825007430', sourceFormat: BarcodeFormat.ean13),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(UnknownProductScreen)),
    );
    expect(find.text('Saving to: Personal'), findsOneWidget);

    await tester.tap(find.text('Saving to: Personal'));
    await tester.pumpAndSettle();
    expect(find.text('Where to save verdicts?'), findsOneWidget);
    await tester.tap(find.text('Семья').last);
    await tester.pumpAndSettle();
    expect(container.read(activeSpaceProvider), Space.group);
    expect(find.text('Saving to: Семья'), findsOneWidget);

    await unmountApp(tester);
  });

  testWidgets('unknown product screen blocks creation in a read-only group and offers only writable contexts', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: true);
    await h.repo.createGroup(name: 'Семья');
    await h.repo.leaveGroup();
    await h.repo.setActiveSpace(Space.group);

    await tester.pumpWidget(
      wrapApp(
        h,
        const UnknownProductScreen(
          code: GtinProductCode('04605825007430', sourceFormat: BarcodeFormat.ean13),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('This group is read-only. Choose Personal or another group to create the product.'),
      findsOneWidget,
    );
    final FilledButton add = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Add product'),
    );
    expect(add.onPressed, isNull);
    final OutlinedButton addPhoto = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Add with photo…'),
    );
    expect(addPhoto.onPressed, isNull);

    await tester.tap(find.text('Saving to: Семья'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'Personal'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Семья'), findsNothing);
    expect(find.widgetWithText(ListTile, 'Create group'), findsNothing);
    expect(find.widgetWithText(ListTile, 'Manage groups'), findsNothing);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    await unmountApp(tester);
  });
}
