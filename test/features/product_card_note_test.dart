import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/data/setting_keys.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/features/catalog/presentation/catalog_page.dart';
import 'package:tastememory/features/verdict/presentation/product_card_screen.dart';

import '../support/test_harness.dart';

const String _gtin = '04605825007430';

void main() {
  setUpAll(setUpTestHarness);

  testWidgets('lock to Personal clears the group note so the next verdict does not bring it back', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Me', withFamily: true);
    await h.repo.createGroup(name: 'Family');
    final Product p = await h.repo.quickAddProduct(gtin14: _gtin, name: 'Yogurt');
    await h.repo.putVerdict(
      productRef: p.ref,
      space: Space.group,
      value: VerdictValue.buy,
      note: 'group note',
    );
    await h.repo.setSetting(SettingKeys.lockWarned, '1');

    await tester.pumpWidget(wrapApp(h, ProductCardScreen(productRef: p.ref)));
    await settleDatabase(tester);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'group note');

    await tester.tap(find.text('Only for me'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);

    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
    final List<Verdict> afterLock = await repoVerdicts(tester, h);
    expect(
      afterLock.firstWhere((Verdict v) => v.space == Space.personal).note,
      'group note',
    );
    expect(
      afterLock.firstWhere((Verdict v) => v.space == Space.group).deleted,
      isTrue,
    );

    await tester.tap(find.text('Buy'));
    await settleDatabase(tester);
    final Verdict activeGroup = (await repoVerdicts(tester, h))
        .firstWhere((Verdict v) => v.space == Space.group && !v.deleted);
    expect(activeGroup.note, isNull);
    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('a failed note write shows an error, never "Note saved"', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Me', withFamily: true);
    await h.repo.createGroup(name: 'Family');
    final Product p = await h.repo.quickAddProduct(gtin14: _gtin, name: 'Yogurt');
    await h.repo.putVerdict(productRef: p.ref, space: Space.group, value: VerdictValue.buy);

    await tester.pumpWidget(wrapApp(h, ProductCardScreen(productRef: p.ref)));
    await settleDatabase(tester);
    await tester.enterText(find.byType(TextField), 'updated note');
    // Leave the group directly (no rebuild of the card): the next write is
    // rejected by the repository guard while the old button is still on screen.
    await h.repo.leaveGroup();
    await tester.tap(find.text('Save note'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);

    expect(find.text('Note saved'), findsNothing);
    expect(find.text('Could not complete the action. Please try again.'), findsOneWidget);
    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('undo from the snackbar works after leaving the product card', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Me', withFamily: false);
    final Product p = await h.repo.quickAddProduct(gtin14: _gtin, name: 'Yogurt');
    await h.repo.putVerdict(
      productRef: p.ref,
      space: Space.personal,
      value: VerdictValue.buy,
      note: 'keep me',
    );

    await tester.pumpWidget(wrapApp(h, const CatalogPage()));
    await settleDatabase(tester);
    await tester.tap(find.text('Yogurt'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);

    await tester.ensureVisible(find.text('Delete verdict'));
    await tester.tap(find.text('Delete verdict'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Undo'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);

    final Verdict restored = (await repoVerdicts(tester, h)).single;
    expect(restored.deleted, isFalse);
    expect(restored.value, VerdictValue.buy);
    expect(restored.note, 'keep me');
    await drainSnackBars(tester);
    await unmountApp(tester);
  });
}
