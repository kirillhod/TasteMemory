import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/features/catalog/presentation/catalog_page.dart';

import '../../support/test_harness.dart';

void main() {
  setUpAll(setUpTestHarness);

  Future<void> pumpThree(WidgetTester tester, TestHarness h) async {
    useTallViewport(tester);
    await h.repo.createManualProduct(name: 'Alpha');
    await h.repo.createManualProduct(name: 'Beta');
    await h.repo.createManualProduct(name: 'Gamma');
    await tester.pumpWidget(wrapApp(h, const CatalogPage()));
    await settleDatabase(tester);
  }

  testWidgets('long-press selects rows and sets a bulk verdict', (WidgetTester tester) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    await pumpThree(tester, h);

    await tester.longPress(find.text('Alpha'));
    await tester.pumpAndSettle();
    expect(find.text('1 selected'), findsOneWidget);
    await tester.tap(find.text('Beta'));
    await tester.pumpAndSettle();
    expect(find.text('2 selected'), findsOneWidget);

    await tester.tap(find.text('Verdict'));
    await tester.pumpAndSettle();
    expect(find.text('Set verdict'), findsOneWidget);
    await tester.tap(find.widgetWithText(ListTile, 'Never'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);

    expect(find.textContaining('selected'), findsNothing);
    final List<Verdict> verdicts = await repoVerdicts(tester, h);
    expect(verdicts, hasLength(2));
    expect(verdicts.every((Verdict v) => v.value == VerdictValue.never), isTrue);
    expect(find.text('Verdicts updated: 2'), findsOneWidget);
    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('Select button + Select all adds to try; bulk delete confirms and removes', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    await pumpThree(tester, h);

    await tester.tap(find.byTooltip('Select'));
    await tester.pumpAndSettle();
    expect(find.text('0 selected'), findsOneWidget);
    await tester.tap(find.text('Select all'));
    await tester.pumpAndSettle();
    expect(find.text('3 selected'), findsOneWidget);
    await tester.tap(find.text('To try'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    final List<TryEntry> tryItems = await repoTryItems(tester, h);
    expect(tryItems, hasLength(3));
    expect(find.text('Added to “To try”: 3'), findsOneWidget);
    await drainSnackBars(tester);

    await tester.longPress(find.text('Alpha'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete products: 1?'), findsOneWidget);
    await tester.tap(
      find.descendant(of: find.byType(AlertDialog), matching: find.text('Delete')),
    );
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Alpha'), findsNothing);
    expect(find.text('Beta'), findsOneWidget);
    expect(find.text('Products deleted: 1'), findsOneWidget);
    await drainSnackBars(tester);
    await unmountApp(tester);
  });
}
