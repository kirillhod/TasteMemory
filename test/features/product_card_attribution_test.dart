import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/features/verdict/presentation/product_card_screen.dart';

import '../support/test_harness.dart';

void main() {
  setUpTestHarness();

  testWidgets('OFF attribution reflects local user photo and manual edits', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);

    // Pure OFF product: full brand/photo/details attribution.
    final Product offProduct = await h.repo.quickAddProduct(
      gtin14: '04605825007430',
      name: 'Milk',
    );
    await h.repo.applyOffEnrichment(
      ref: offProduct.ref,
      name: 'Milk',
      brand: 'Brand',
      imageUrl: 'https://example.com/milk.jpg',
      ingredients: 'Milk',
      overwriteName: false,
    );
    await tester.pumpWidget(wrapApp(h, ProductCardScreen(productRef: offProduct.ref)));
    await settleDatabase(tester);
    expect(find.text('Бренд, фото и характеристики: Open Food Facts (ODbL)'), findsOneWidget);
    await unmountApp(tester);

    // OFF product with a user-owned local photo: photo is no longer attributed to OFF.
    final Directory tmp = Directory.systemTemp.createTempSync('tm_off_attr_');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final File photo = File('${tmp.path}/photo.jpg')..writeAsBytesSync(<int>[0xFF, 0xD8, 0xFF]);
    final Product photoProduct = await h.repo.quickAddProduct(
      gtin14: '04607003121549',
      name: 'Yogurt',
      photoPath: photo.path,
    );
    await h.repo.applyOffEnrichment(
      ref: photoProduct.ref,
      name: 'Yogurt',
      brand: 'Brand',
      imageUrl: 'https://example.com/yogurt.jpg',
      ingredients: 'Milk',
      overwriteName: false,
    );
    await tester.pumpWidget(wrapApp(h, ProductCardScreen(productRef: photoProduct.ref)));
    await settleDatabase(tester);
    expect(find.text('Бренд и характеристики: Open Food Facts (ODbL)'), findsOneWidget);
    expect(find.text('Бренд, фото и характеристики: Open Food Facts (ODbL)'), findsNothing);
    await unmountApp(tester);

    // User-edited OFF product: only "some product data" is attributed.
    final Product editedProduct = await h.repo.quickAddProduct(
      gtin14: '04610003252786',
      name: 'Cheese',
    );
    await h.repo.applyOffEnrichment(
      ref: editedProduct.ref,
      name: 'Cheese',
      brand: 'Brand',
      imageUrl: 'https://example.com/cheese.jpg',
      ingredients: 'Milk',
      overwriteName: false,
    );
    await h.repo.updateProduct(ref: editedProduct.ref, name: 'Cheese', brand: 'My brand');
    await tester.pumpWidget(wrapApp(h, ProductCardScreen(productRef: editedProduct.ref)));
    await settleDatabase(tester);
    expect(find.text('Часть данных о товаре: Open Food Facts (ODbL)'), findsOneWidget);
    await unmountApp(tester);

    // Manual product with hand-typed characteristics has no OFF attribution.
    final Product manual = await h.repo.createManualProduct(name: 'Homemade');
    await h.repo.updateProduct(ref: manual.ref, name: 'Homemade', ingredients: 'Salt');
    await tester.pumpWidget(wrapApp(h, ProductCardScreen(productRef: manual.ref)));
    await settleDatabase(tester);
    expect(find.textContaining('Open Food Facts'), findsNothing);
    await unmountApp(tester);
  });
}
