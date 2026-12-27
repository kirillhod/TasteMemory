import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/features/shopping/presentation/shopping_list_screen.dart';
import 'package:tastememory/features/verdict/presentation/product_card_screen.dart';

import '../support/test_harness.dart';

void main() {
  setUpTestHarness();

  testWidgets('shopping +/- buttons are 48dp, labelled and fit 200% text', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final SemanticsHandle semantics = tester.ensureSemantics();

    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product p = await h.repo.createManualProduct(name: 'Bananas');
    final ShoppingList list = await h.repo.createShoppingList(name: 'Shop');
    await h.repo.addShoppingItem(listId: list.id, productRef: p.ref, qtyNeeded: 2, unit: 'kg');

    await tester.pumpWidget(wrapApp(h, ShoppingListScreen(listId: list.id)));
    await settleDatabase(tester);

    final Finder minusButton = find.ancestor(
      of: find.byIcon(Icons.remove_circle_outline),
      matching: find.byType(IconButton),
    );
    final Finder plusButton = find.ancestor(
      of: find.byIcon(Icons.add_circle_outline),
      matching: find.byType(IconButton),
    );
    expect(tester.getSize(minusButton).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(minusButton).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(plusButton).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(plusButton).height, greaterThanOrEqualTo(48));
    expect(find.byTooltip('Уменьшить количество'), findsOneWidget);
    expect(find.byTooltip('Увеличить количество'), findsOneWidget);
    expect(tester.getSemantics(minusButton).getSemanticsData().tooltip, 'Уменьшить количество');
    expect(tester.getSemantics(plusButton).getSemanticsData().tooltip, 'Увеличить количество');
    expect(tester.takeException(), isNull);

    semantics.dispose();
    await unmountApp(tester);
  });

  testWidgets('product star buttons are 48dp and labelled', (WidgetTester tester) async {
    useTallViewport(tester);
    final SemanticsHandle semantics = tester.ensureSemantics();

    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    await seedPersonalVerdict(
      h,
      gtin: '04605825007430',
      name: 'Milk',
      value: VerdictValue.buy,
      stars: 3,
    );

    await tester.pumpWidget(wrapApp(h, const ProductCardScreen(productRef: '04605825007430')));
    await settleDatabase(tester);
    await tester.ensureVisible(find.byTooltip('Оценка 1 из 5'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Оценка 1 из 5'), findsOneWidget);
    expect(find.byTooltip('Оценка 5 из 5'), findsOneWidget);
    final Finder starButton = find.ancestor(
      of: find.byTooltip('Оценка 4 из 5'),
      matching: find.byType(IconButton),
    );
    expect(tester.getSize(starButton).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(starButton).height, greaterThanOrEqualTo(48));
    expect(tester.getSemantics(starButton).getSemanticsData().tooltip, 'Оценка 4 из 5');

    semantics.dispose();
    await unmountApp(tester);
  });

  testWidgets('active shopping trip puts Finish as a bottom CTA', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product p = await h.repo.createManualProduct(name: 'Bananas');
    final ShoppingList list = await h.repo.createShoppingList(name: 'Shop');
    await h.repo.addShoppingItem(listId: list.id, productRef: p.ref, qtyNeeded: 2, unit: 'kg');
    await h.repo.startShoppingList(list.id);

    await tester.pumpWidget(wrapApp(h, ShoppingListScreen(listId: list.id)));
    await settleDatabase(tester);

    expect(find.byTooltip('Начать покупки'), findsNothing);
    final Finder finish = find.byTooltip('Завершить покупки');
    expect(finish, findsOneWidget);
    expect(find.text('Завершить покупки'), findsOneWidget);
    expect(tester.getCenter(finish).dy, greaterThan(640 * 0.65));
    expect(tester.getSize(find.byType(FilledButton)), isNotNull);
    expect(tester.takeException(), isNull);

    await unmountApp(tester);
  });

  testWidgets('product card keeps the verdict above OFF details', (WidgetTester tester) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    await seedPersonalVerdict(
      h,
      gtin: '04605825007430',
      name: 'Milk',
      value: VerdictValue.buy,
      stars: 3,
    );
    await h.repo.updateProduct(ref: '04605825007430', name: 'Milk', ingredients: 'Milk');

    await tester.pumpWidget(wrapApp(h, const ProductCardScreen(productRef: '04605825007430')));
    await settleDatabase(tester);

    expect(
      tester.getTopLeft(find.text('Мой вердикт')).dy,
      lessThan(tester.getTopLeft(find.text('Состав и характеристики')).dy),
    );
    await unmountApp(tester);
  });
}
