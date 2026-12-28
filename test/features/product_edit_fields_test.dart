import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/features/manual/product_edit_screen.dart';
import 'package:tastememory/features/verdict/presentation/product_card_screen.dart';

import '../support/test_harness.dart';

void main() {
  setUpTestHarness();

  testWidgets('product edit screen edits all characteristics and clearing sticks (ADR-041)', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product product = await h.repo.createManualProduct(name: 'Товар');

    await tester.pumpWidget(wrapApp(h, ProductCardScreen(productRef: product.ref)));
    await settleDatabase(tester);
    await tester.tap(find.byTooltip('Edit product'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.byType(ProductEditScreen), findsOneWidget);

    Future<void> fill(String label, String value) async {
      final Finder field = find.widgetWithText(TextField, label);
      expect(field, findsOneWidget, reason: label);
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
    }

    await fill('Product name', 'Мой сыр');
    await fill('Brand (optional)', 'Ферма');
    await fill('Ingredients', 'Молоко, соль');
    await fill('Allergens', 'лактоза');
    await fill('Weight', '300 г');
    await fill('Category', 'Сыры');
    await fill('Manufacturer', 'Сыроварня');
    await fill('Place of manufacture', 'Тверь');

    await tester.ensureVisible(find.text('Save changes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);

    Product stored = (await h.repo.productByRef(product.ref))!;
    expect(stored.name, 'Мой сыр');
    expect(stored.brand, 'Ферма');
    expect(stored.ingredients, 'Молоко, соль');
    expect(stored.allergens, 'лактоза');
    expect(stored.quantity, '300 г');
    expect(stored.categories, 'Сыры');
    expect(stored.manufacturer, 'Сыроварня');
    expect(stored.origin, 'Тверь');
    expect(stored.userEdited, isTrue);
    await drainSnackBars(tester);

    // Reopen and clear a few fields: empty inputs become null and stay cleared.
    await tester.tap(find.byTooltip('Edit product'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    await fill('Ingredients', '');
    await fill('Allergens', '');
    await tester.ensureVisible(find.text('Save changes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    stored = (await h.repo.productByRef(product.ref))!;
    expect(stored.ingredients, isNull);
    expect(stored.allergens, isNull);
    expect(stored.manufacturer, 'Сыроварня');
    expect(stored.origin, 'Тверь');

    // A later OFF arrival does not restore or overwrite user-edited data.
    await h.repo.applyOffEnrichment(
      ref: product.ref,
      name: 'OFF',
      brand: 'OFF',
      ingredients: 'Старое',
      allergens: 'молоко',
      overwriteName: true,
    );
    stored = (await h.repo.productByRef(product.ref))!;
    expect(stored.name, 'Мой сыр');
    expect(stored.brand, 'Ферма');
    expect(stored.ingredients, isNull);
    expect(stored.allergens, isNull);

    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('product edit: save stays visible and leaving dirty asks before discarding', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product product = await h.repo.createManualProduct(name: 'Товар');
    h.photos.nextPath = 'picked-photo.webp';

    await tester.pumpWidget(wrapApp(h, ProductCardScreen(productRef: product.ref)));
    await settleDatabase(tester);
    await tester.tap(find.byTooltip('Edit product'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.byType(ProductEditScreen), findsOneWidget);

    // The save button is in the persistent bottom bar even without scrolling.
    final Finder save = find.text('Save changes');
    expect(save, findsOneWidget);
    final Rect saveRect = tester.getRect(save);
    final Size viewport = tester.view.physicalSize / tester.view.devicePixelRatio;
    expect(saveRect.bottom, lessThanOrEqualTo(viewport.height));

    // Change the photo (no text edits) and press back: discard confirmation.
    await tester.tap(find.text('Choose photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose from gallery'));
    await tester.pumpAndSettle();
    expect(find.text('Replace photo'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Product changes are not saved. Leave without saving?'), findsOneWidget);
    await tester.tap(find.text('Stay'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductEditScreen), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.byType(ProductEditScreen), findsNothing);
    final Product stored = (await h.repo.productByRef(product.ref))!;
    expect(stored.photoPath, isNull);

    // A clean screen leaves without a dialog.
    await tester.tap(find.byTooltip('Edit product'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.byType(ProductEditScreen), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Product changes are not saved. Leave without saving?'), findsNothing);
    expect(find.byType(ProductCardScreen), findsOneWidget);

    await unmountApp(tester);
  });
}
