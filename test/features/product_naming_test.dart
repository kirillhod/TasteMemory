import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/features/manual/manual_add_screen.dart';
import 'package:tastememory/features/verdict/presentation/product_card_screen.dart';

import '../support/test_harness.dart';

void main() {
  setUpAll(setUpTestHarness);

  testWidgets('manual add saves an optional brand separately', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);

    await tester.pumpWidget(wrapApp(h, const ManualAddScreen()));
    await tester.pumpAndSettle();
    final Finder fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Кола Zero');
    await tester.enterText(fields.at(1), 'Coca-Cola');
    await tester.tap(find.text('Add product'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);

    final List<Product> products = await repoProducts(tester, h);
    expect(products.single.name, 'Кола Zero');
    expect(products.single.brand, 'Coca-Cola');
    expect(products.single.manufacturer, isNull);
    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('duplicate suggestion understands Cyrillic and Latin spellings', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    await h.repo.createManualProduct(
      name: 'Coca-Cola Zero',
      brand: 'Coca-Cola',
    );

    await tester.pumpWidget(wrapApp(h, const ManualAddScreen()));
    await settleDatabase(tester);
    await tester.enterText(find.byType(TextField).first, 'кола');
    await tester.pumpAndSettle();

    expect(find.text('Looks like this product already exists'), findsOneWidget);
    expect(find.text('Open “Coca-Cola Zero”'), findsOneWidget);
    await unmountApp(tester);
  });

  testWidgets('binding a code to an existing product refuses a code owned by another product', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    await h.repo.createManualProduct(name: 'Coca-Cola Zero', brand: 'Coca-Cola');
    final Product other = await h.repo.createManualProduct(name: 'Other product');
    await h.repo.bindCode(code: '2010003007911', productRef: other.ref, kind: CodeKind.weight);

    await tester.pumpWidget(wrapApp(h, const ManualAddScreen()));
    await settleDatabase(tester);
    final Finder fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'кола');
    await tester.pumpAndSettle();
    await tester.enterText(fields.at(2), '2010003007911');
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Bind code to'));
    await tester.pumpAndSettle();

    expect(find.textContaining('This code is already bound to'), findsOneWidget);
    expect(await h.repo.lookupProductRef('2010003007911'), other.ref);
    expect(find.byType(ManualAddScreen), findsOneWidget);
    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('manual add refuses a code equal to another product GTIN', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    const String gtin = '05449000000996';
    final Product existing = await h.repo.quickAddProduct(gtin14: gtin, name: 'Coca-Cola');

    await tester.pumpWidget(wrapApp(h, const ManualAddScreen()));
    await tester.pumpAndSettle();
    final Finder fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'New drink');
    await tester.enterText(fields.at(2), gtin);
    await tester.tap(find.text('Add product'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);

    expect(find.textContaining('This code is already bound to'), findsOneWidget);
    expect(await h.repo.lookupProductRef(gtin), existing.ref);
    expect(await repoProducts(tester, h), hasLength(1));
    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('product card never shows a brand as the manufacturer', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product product = await h.repo.createManualProduct(
      name: 'Напиток',
      brand: 'Coca-Cola',
    );
    await h.repo.updateProduct(
      ref: product.ref,
      name: 'Напиток',
      ingredients: 'Вода, сахар',
    );

    await tester.pumpWidget(
      wrapApp(h, ProductCardScreen(productRef: product.ref)),
    );
    await settleDatabase(tester);
    expect(find.text('Coca-Cola'), findsOneWidget);

    await tester.tap(find.text('Ingredients and details'));
    await tester.pumpAndSettle();
    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('Manufacturer'), findsNothing);
    expect(find.text('Coca-Cola'), findsOneWidget);
    await unmountApp(tester);
  });
}
