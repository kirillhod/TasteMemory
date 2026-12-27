import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tastememory/features/scanner/application/scanner_providers.dart';
import 'package:tastememory/features/scanner/presentation/scanner_tab.dart';
import 'package:tastememory/features/shell/home_shell.dart';
import 'package:tastememory/features/shell/home_tab.dart';
import 'package:tastememory/features/shopping/presentation/shopping_lists_page.dart';
import 'package:tastememory/features/shopping/presentation/shopping_list_screen.dart';

import '../support/test_harness.dart';

class _FakeScannerController extends MobileScannerController {
  _FakeScannerController() : super(autoStart: false);

  @override
  Future<void> start({CameraFacing? cameraDirection, CameraLensType? cameraLensType}) async {}

  @override
  Future<void> stop() async {}
}

void main() {
  setUpTestHarness();

  testWidgets('system Back inside an embedded shopping list returns to the lists overview', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    await h.repo.createShoppingList(name: 'Shop');

    await tester.pumpWidget(wrapApp(h, const ShoppingListsPage()));
    await settleDatabase(tester);
    expect(find.text('Shop'), findsOneWidget);

    await tester.tap(find.text('Shop'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.byType(ShoppingListScreen), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.byType(ShoppingListScreen), findsNothing);
    expect(find.text('Shop'), findsOneWidget);

    await unmountApp(tester);
  });

  testWidgets('system Back cancels scanner invite mode instead of closing the shell', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final _FakeScannerController camera = _FakeScannerController();

    await tester.pumpWidget(
      wrapApp(
        h,
        const HomeShell(),
        overrides: [scannerControllerProvider.overrideWithValue(camera)],
      ),
    );
    for (int i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 30));
    }
    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(HomeShell)),
    );
    container.read(scannerPurposeProvider.notifier).set(ScannerPurpose.invite);
    container.read(homeTabProvider.notifier).select(HomeTab.scan);
    for (int i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 30));
    }
    expect(find.byType(ScannerTab), findsOneWidget);

    await tester.binding.handlePopRoute();
    for (int i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 30));
    }
    expect(container.read(scannerPurposeProvider), ScannerPurpose.product);
    expect(find.byType(HomeShell), findsOneWidget);

    await unmountApp(tester);
  });
}
