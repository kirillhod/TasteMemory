import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/data/setting_keys.dart';
import 'package:tastememory/features/catalog/presentation/catalog_page.dart';
import 'package:tastememory/features/manual/manual_add_screen.dart';
import 'package:tastememory/features/verdict/presentation/product_card_screen.dart';

import '../../support/test_harness.dart';

void main() {
  setUpAll(setUpTestHarness);

  testWidgets('empty catalog shows the first-product guide; Later hides it for good', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);

    await tester.pumpWidget(wrapApp(h, const CatalogPage()));
    await settleDatabase(tester);

    expect(find.text('Nothing here yet'), findsOneWidget);
    expect(find.text('Scan a barcode in a store'), findsOneWidget);
    expect(find.text('Tap Buy, Never or Neutral'), findsOneWidget);
    expect(find.text('Scan a product'), findsOneWidget);
    expect(find.text('Add manually'), findsOneWidget);
    expect(find.text('Later'), findsOneWidget);

    await tester.ensureVisible(find.text('Later'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);

    expect(await h.repo.getSetting(SettingKeys.ftueFirstProductDismissed), '1');
    expect(find.text('Later'), findsNothing);
    expect(find.text('Scan a barcode in a store'), findsNothing);
    expect(find.text('Scan a product'), findsOneWidget);
    expect(find.text('Add manually'), findsOneWidget);

    await unmountApp(tester);
    await tester.pumpWidget(wrapApp(h, const CatalogPage()));
    await settleDatabase(tester);
    expect(find.text('Later'), findsNothing);
    expect(find.text('Scan a barcode in a store'), findsNothing);
    await unmountApp(tester);
  });

  testWidgets('Add manually from the empty state opens the new product card', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);

    await tester.pumpWidget(wrapApp(h, const CatalogPage()));
    await settleDatabase(tester);

    await tester.ensureVisible(find.text('Add manually'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add manually'));
    await tester.pumpAndSettle();
    expect(find.byType(ManualAddScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Домашний хлеб');
    await tester.tap(find.text('Add product'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);

    expect(find.byType(ProductCardScreen), findsOneWidget);
    expect(find.text('Домашний хлеб'), findsWidgets);

    await drainSnackBars(tester);
    await unmountApp(tester);
  });
}
