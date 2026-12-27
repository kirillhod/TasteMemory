import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/ui/readable_width.dart';
import 'package:tastememory/core/ui/window_size.dart';
import 'package:tastememory/features/catalog/presentation/catalog_page.dart';
import 'package:tastememory/features/shell/home_shell.dart';
import 'package:tastememory/features/shell/home_tab.dart';

import '../support/test_harness.dart';

void main() {
  setUpTestHarness();

  test('window size classes follow Material 3 width breakpoints', () {
    expect(AppWindowSize.fromWidth(359), AppWindowSize.compact);
    expect(AppWindowSize.fromWidth(599.9), AppWindowSize.compact);
    expect(AppWindowSize.fromWidth(600), AppWindowSize.medium);
    expect(AppWindowSize.fromWidth(839.9), AppWindowSize.medium);
    expect(AppWindowSize.fromWidth(840), AppWindowSize.expanded);
    expect(AppWindowSize.fromWidth(1280), AppWindowSize.expanded);
    expect(AppWindowSize.compact.usesRail, isFalse);
    expect(AppWindowSize.medium.usesRail, isTrue);
    expect(AppWindowSize.expanded.usesRail, isTrue);
  });

  Future<ProviderContainer> pumpShell(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    await tester.pumpWidget(wrapApp(h, const HomeShell()));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    return ProviderScope.containerOf(tester.element(find.byType(HomeShell)));
  }

  testWidgets('compact phone keeps the five-tab bottom bar', (WidgetTester tester) async {
    await pumpShell(tester, const Size(360, 640));

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    expect(tester.takeException(), isNull);
    await unmountApp(tester);
  });

  testWidgets('landscape phone uses a labelled rail and keeps tab switching', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await pumpShell(tester, const Size(800, 400));

    expect(find.byType(NavigationBar), findsNothing);
    final Finder railFinder = find.byType(NavigationRail);
    expect(railFinder, findsOneWidget);
    final NavigationRail rail = tester.widget<NavigationRail>(railFinder);
    expect(rail.extended, isFalse);
    expect(rail.labelType, NavigationRailLabelType.all);
    expect(rail.scrollable, isTrue);
    expect(rail.destinations.length, 5);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('На пробу'));
    await tester.pump();
    expect(container.read(homeTabProvider), HomeTab.tryQueue);

    await tester.tap(find.text('Списки'));
    await tester.pump();
    expect(container.read(homeTabProvider), HomeTab.shopping);
    expect(tester.takeException(), isNull);
    await unmountApp(tester);
  });

  testWidgets('expanded tablet shows an extended rail and readable-width content', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await pumpShell(tester, const Size(1200, 900));

    final NavigationRail rail = tester.widget<NavigationRail>(
      find.byType(NavigationRail),
    );
    expect(rail.extended, isTrue);
    expect(find.byType(NavigationBar), findsNothing);

    final Finder catalog = find.byType(CatalogPage);
    expect(catalog, findsOneWidget);
    expect(tester.getSize(catalog).width, greaterThan(0));
    // The page content is centered in a readable column, not stretched to 1200.
    expect(
      tester.widget<ReadableWidth>(find.byType(ReadableWidth).first).maxWidth,
      720,
    );
    final Finder content = find
        .descendant(of: catalog, matching: find.byType(Column))
        .first;
    expect(tester.getSize(content).width, lessThanOrEqualTo(720));

    await tester.tap(find.text('Группа'));
    await tester.pump();
    expect(container.read(homeTabProvider), HomeTab.group);
    expect(tester.takeException(), isNull);
    await unmountApp(tester);
  });

  testWidgets('short landscape height does not overflow the rail', (
    WidgetTester tester,
  ) async {
    await pumpShell(tester, const Size(800, 300));
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(tester.takeException(), isNull);
    await unmountApp(tester);
  });
}
