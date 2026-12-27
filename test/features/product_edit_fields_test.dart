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
    await tester.tap(find.byTooltip('Редактировать товар'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.byType(ProductEditScreen), findsOneWidget);

    Future<void> fill(String label, String value) async {
      final Finder field = find.widgetWithText(TextField, label);
      expect(field, findsOneWidget, reason: label);
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
    }

    await fill('Название товара', 'Мой сыр');
    await fill('Бренд (необязательно)', 'Ферма');
    await fill('Состав', 'Молоко, соль');
    await fill('Аллергены', 'лактоза');
    await fill('Вес', '300 г');
    await fill('Категория', 'Сыры');
    await fill('Производитель', 'Сыроварня');
    await fill('Место производства', 'Тверь');

    await tester.ensureVisible(find.text('Сохранить изменения'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сохранить изменения'));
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
    await tester.tap(find.byTooltip('Редактировать товар'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    await fill('Состав', '');
    await fill('Аллергены', '');
    await tester.ensureVisible(find.text('Сохранить изменения'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сохранить изменения'));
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
    await tester.tap(find.byTooltip('Редактировать товар'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.byType(ProductEditScreen), findsOneWidget);

    // The save button is in the persistent bottom bar even without scrolling.
    final Finder save = find.text('Сохранить изменения');
    expect(save, findsOneWidget);
    final Rect saveRect = tester.getRect(save);
    final Size viewport = tester.view.physicalSize / tester.view.devicePixelRatio;
    expect(saveRect.bottom, lessThanOrEqualTo(viewport.height));

    // Change the photo (no text edits) and press back: discard confirmation.
    await tester.tap(find.text('Выбрать фото'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Выбрать из галереи'));
    await tester.pumpAndSettle();
    expect(find.text('Заменить фото'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Изменения карточки не сохранены. Выйти без сохранения?'), findsOneWidget);
    await tester.tap(find.text('Остаться'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductEditScreen), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Не сохранять'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.byType(ProductEditScreen), findsNothing);
    final Product stored = (await h.repo.productByRef(product.ref))!;
    expect(stored.photoPath, isNull);

    // A clean screen leaves without a dialog.
    await tester.tap(find.byTooltip('Редактировать товар'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.byType(ProductEditScreen), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Изменения карточки не сохранены. Выйти без сохранения?'), findsNothing);
    expect(find.byType(ProductCardScreen), findsOneWidget);

    await unmountApp(tester);
  });
}
