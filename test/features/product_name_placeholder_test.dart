import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tastememory/core/barcode/code_resolver.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/features/manual/product_edit_screen.dart';
import 'package:tastememory/features/scanner/presentation/unknown_product_screen.dart';
import 'package:tastememory/features/verdict/presentation/product_card_screen.dart';

import '../support/test_harness.dart';

void main() {
  setUpTestHarness();

  testWidgets('empty name saves an honest Untitled placeholder and the card offers naming it', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    h.off.result = null;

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
      find.textContaining('сохранится как «Без названия»'),
      findsOneWidget,
    );

    await tester.tap(find.text('Добавить товар'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);

    final Product product = (await h.repo.productByRef('04605825007430'))!;
    expect(product.name, 'Без названия');
    expect(h.off.calls, 1);
    expect(find.byType(ProductCardScreen), findsOneWidget);
    expect(find.text('Название не указано'), findsOneWidget);

    await tester.ensureVisible(find.text('Указать название'));
    await tester.tap(find.text('Указать название'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductEditScreen), findsOneWidget);

    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('named products do not show the missing-name banner', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product product = await h.repo.quickAddProduct(
      gtin14: '04605825007430',
      name: 'Йогурт',
    );

    await tester.pumpWidget(
      wrapApp(h, ProductCardScreen(productRef: product.ref)),
    );
    await settleDatabase(tester);
    expect(find.text('Название не указано'), findsNothing);
    expect(find.text('Указать название'), findsNothing);
    await unmountApp(tester);
  });
}
