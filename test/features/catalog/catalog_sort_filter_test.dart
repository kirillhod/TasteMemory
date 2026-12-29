import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/data/setting_keys.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/features/catalog/presentation/catalog_page.dart';

import '../../support/test_harness.dart';

void main() {
  setUpAll(setUpTestHarness);

  List<String> visibleNames(WidgetTester tester) => tester
      .widgetList<ListTile>(find.byType(ListTile))
      .map((ListTile tile) => (tile.title! as Text).data!)
      .toList();

  testWidgets('catalog sorts, filters unrated, searches notes and resets empty results', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final DateTime day1 = DateTime.utc(2026, 1, 1, 10);
    final DateTime day2 = DateTime.utc(2026, 1, 2, 10);
    final DateTime day3 = DateTime.utc(2026, 1, 3, 10);

    h.clock = () => day1;
    final Product alpha = await h.repo.createManualProduct(name: 'Alpha');
    await h.repo.putVerdict(
      productRef: alpha.ref,
      space: Space.personal,
      value: VerdictValue.buy,
      stars: 3,
      note: 'вкусно дома',
    );
    h.clock = () => day2;
    await h.repo.createManualProduct(name: 'Gamma');
    h.clock = () => day3;
    final Product beta = await h.repo.createManualProduct(name: 'Beta');
    await h.repo.putVerdict(
      productRef: beta.ref,
      space: Space.personal,
      value: VerdictValue.neutral,
      stars: 5,
    );

    await tester.pumpWidget(wrapApp(h, const CatalogPage()));
    await settleDatabase(tester);

    expect(visibleNames(tester), <String>['Alpha', 'Beta', 'Gamma']);
    expect(find.text('All · 3'), findsOneWidget);
    expect(find.byTooltip('Filter by verdict'), findsOneWidget);

    // Sort by my stars: Beta (5) → Alpha (3) → Gamma (unrated).
    await tester.tap(find.byTooltip('Sort products'));
    await tester.pumpAndSettle();
    expect(find.text('Sort products'), findsOneWidget);
    await tester.tap(find.text('Top rated'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(visibleNames(tester), <String>['Beta', 'Alpha', 'Gamma']);
    expect(await h.repo.getSetting(SettingKeys.catalogSort), 'myStars');

    // Sort by recently added: Beta (day 3) → Gamma (day 2) → Alpha (day 1).
    await tester.tap(find.byTooltip('Sort products'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recently added'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(visibleNames(tester), <String>['Beta', 'Gamma', 'Alpha']);

    // Filter "No verdict" shows only Gamma.
    await tester.tap(find.byTooltip('Filter by verdict'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('No verdict'));
    await tester.pumpAndSettle();
    expect(visibleNames(tester), <String>['Gamma']);

    // Search matches my verdict note, together with the active filter reset.
    await tester.tap(find.byTooltip('Filter by verdict'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'дома');
    await tester.pumpAndSettle();
    expect(visibleNames(tester), <String>['Alpha']);

    // No matches: honest empty state with a reset action.
    await tester.enterText(find.byType(TextField), 'нет такого');
    await tester.pumpAndSettle();
    expect(find.text('Nothing found'), findsOneWidget);
    expect(find.text('Reset search and filters'), findsOneWidget);
    await tester.tap(find.text('Reset search and filters'));
    await tester.pumpAndSettle();
    expect(visibleNames(tester), hasLength(3));

    await unmountApp(tester);
  });
}
