import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/features/verdict/presentation/product_card_screen.dart';

import '../support/test_harness.dart';

void main() {
  setUpTestHarness();

  Future<TestHarness> prepare(WidgetTester tester) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    return h;
  }

  testWidgets('scanner product card has a bottom Add another action that returns to scanner', (
    WidgetTester tester,
  ) async {
    final TestHarness h = await prepare(tester);
    final Product product = await h.repo.quickAddProduct(
      gtin14: '04605825007430',
      name: 'Йогурт',
    );

    await tester.pumpWidget(
      wrapApp(
        h,
        Builder(
          builder: (BuildContext context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext _) => ProductCardScreen(
                      productRef: product.ref,
                      fromScanner: true,
                    ),
                  ),
                ),
                child: const Text('scanner'),
              ),
            ),
          ),
        ),
      ),
    );
    await settleDatabase(tester);
    await tester.tap(find.text('scanner'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);

    expect(find.byType(ProductCardScreen), findsOneWidget);
    await tester.tap(find.text('Добавить ещё'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductCardScreen), findsNothing);
    expect(find.text('scanner'), findsOneWidget);

    // A card opened from the catalog does not show the scanner action.
    await tester.pumpWidget(
      wrapApp(h, ProductCardScreen(productRef: product.ref)),
    );
    await settleDatabase(tester);
    expect(find.text('Добавить ещё'), findsNothing);
    await unmountApp(tester);
  });

  testWidgets('Add another respects an unsaved note before leaving', (
    WidgetTester tester,
  ) async {
    final TestHarness h = await prepare(tester);
    final Product product = await h.repo.quickAddProduct(
      gtin14: '04605825007430',
      name: 'Йогурт',
    );
    await h.repo.putVerdict(
      productRef: product.ref,
      space: Space.personal,
      value: VerdictValue.buy,
    );

    await tester.pumpWidget(
      wrapApp(
        h,
        ProductCardScreen(productRef: product.ref, fromScanner: true),
      ),
    );
    await settleDatabase(tester);

    await tester.enterText(find.byType(TextField), 'приторный');
    await tester.pump();
    await tester.ensureVisible(find.text('Добавить ещё'));
    await tester.tap(find.text('Добавить ещё'));
    await tester.pumpAndSettle();
    expect(find.text('Несохранённая заметка'), findsOneWidget);
    await tester.tap(find.text('Остаться'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductCardScreen), findsOneWidget);

    await tester.tap(find.text('Добавить ещё'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Не сохранять'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductCardScreen), findsNothing);
    await unmountApp(tester);
  });
}
