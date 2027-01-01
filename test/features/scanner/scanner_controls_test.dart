import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tastememory/core/data/setting_keys.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/providers.dart';
import 'package:tastememory/core/theme/app_theme.dart';
import 'package:tastememory/features/scanner/application/scanner_providers.dart';
import 'package:tastememory/features/scanner/presentation/scanner_tab.dart';
import 'package:tastememory/features/shell/home_shell.dart';
import 'package:tastememory/features/verdict/presentation/product_card_screen.dart';

import '../../support/test_harness.dart';

class _FakeScannerController extends MobileScannerController {
  _FakeScannerController() : super(autoStart: false);

  @override
  Future<void> start({CameraFacing? cameraDirection, CameraLensType? cameraLensType}) async {}

  @override
  Future<void> stop() async {}
}

void main() {
  setUpTestHarness();

  Future<TestHarness> pumpScanner(WidgetTester tester) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard();
    await tester.pumpWidget(
      wrapApp(
        h,
        const HomeShell(),
        overrides: [scannerControllerProvider.overrideWithValue(_FakeScannerController())],
      ),
    );
    for (int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 30));
    }
    await tester.tap(find.text('Scan'));
    for (int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 30));
    }
    return h;
  }

  Future<void> pumpFrames(WidgetTester tester) async {
    for (int i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 40));
    }
  }

  testWidgets('scanner torch and gallery sit in the bottom thumb cluster', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpScanner(tester);

    final Finder gallery = find.byKey(const ValueKey<String>('scannerGalleryButton'));
    final Finder torch = find.byTooltip('Flashlight');
    expect(gallery, findsOneWidget);
    expect(torch, findsOneWidget);
    final Rect scannerRect = tester.getRect(find.byType(ScannerTab));
    expect(tester.getCenter(gallery).dy, greaterThan(scannerRect.center.dy));
    expect(tester.getCenter(torch).dy, greaterThan(scannerRect.center.dy));
    expect(tester.getSize(gallery).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(gallery).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(torch).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(torch).height, greaterThanOrEqualTo(48));
    expect(tester.takeException(), isNull);

    await unmountApp(tester);
  });

  testWidgets('manual add from the scanner opens the product card', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final TestHarness h = await pumpScanner(tester);

    await tester.tap(find.text('Manually'));
    for (int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 40));
    }
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Milk');
    await tester.tap(find.text('Add product'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);

    expect(find.byType(ProductCardScreen), findsOneWidget);
    final List<Product> products = await repoProducts(tester, h);
    expect(products.single.name, 'Milk');
    await unmountApp(tester);
  });

  testWidgets('scanner target chip opens the context chooser above the focus layer', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpScanner(tester);

    final Finder target = find.byKey(const ValueKey<String>('scannerContextTarget'));
    expect(target, findsOneWidget);
    await tester.tap(target);
    for (int i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Where to save verdicts?'), findsOneWidget);

    await unmountApp(tester);
  });

  testWidgets('scanner list chip sits above zoom and picks an explicit active list in context', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final TestHarness h = await pumpScanner(tester);
    await h.repo.setActiveSpace(Space.personal);
    final ShoppingList food = await h.repo.createShoppingList(name: 'Продукты');
    final ShoppingList dacha = await h.repo.createShoppingList(name: 'Дача');
    await h.repo.startShoppingList(food.id);
    await h.repo.startShoppingList(dacha.id);
    await pumpFrames(tester);

    final Finder chip = find.byKey(const ValueKey<String>('scannerShoppingTarget'));
    expect(chip, findsOneWidget);
    expect(find.text('List: Дача'), findsOneWidget);
    final Rect scannerRect = tester.getRect(find.byType(ScannerTab));
    final Rect chipRect = tester.getRect(chip);
    final Rect sliderRect = tester.getRect(find.byType(Slider));
    expect(chipRect.center.dy, greaterThan(scannerRect.center.dy));
    expect(chipRect.bottom, lessThanOrEqualTo(sliderRect.top));

    await tester.tap(chip);
    await pumpFrames(tester);
    expect(find.text('Which list to scan into?'), findsOneWidget);
    await tester.tap(find.byKey(ValueKey<String>('scannerList_${food.id}')));
    await pumpFrames(tester);
    expect(find.text('List: Продукты'), findsOneWidget);

    // A group context does not see Personal active trips; its own list is used.
    final GroupManifest group = await h.repo.createGroup(name: 'Семья');
    await pumpFrames(tester);
    expect(find.byKey(const ValueKey<String>('scannerShoppingTarget')), findsNothing);
    final ShoppingList groupList = await h.repo.createShoppingList(
      name: 'Групповые',
      space: Space.group,
      groupId: group.groupId,
    );
    await h.repo.startShoppingList(groupList.id);
    await pumpFrames(tester);
    expect(find.text('List: Групповые'), findsOneWidget);

    // Back to Personal: Personal target is remembered, not the group list.
    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(ScannerTab)),
    );
    container.read(spaceSelectionProvider.notifier).select(Space.personal);
    await pumpFrames(tester);
    expect(find.text('List: Продукты'), findsOneWidget);
    expect(find.text('List: Групповые'), findsNothing);

    await unmountApp(tester);
  });

  testWidgets('scanner bottom controls fit 200% text', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpScanner(tester);

    expect(find.byKey(const ValueKey<String>('scannerGalleryButton')), findsOneWidget);
    expect(find.byTooltip('Flashlight'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // The compact zoom value keeps its natural width and the system text scale
    // (no fixed box / FittedBox down-scaling), while the slider still gets
    // enough width to drag and announces the full "Zoom: N%" to TalkBack.
    final Finder zoomLabel = find.byKey(const ValueKey<String>('scannerZoomLabel'));
    expect(zoomLabel, findsOneWidget);
    expect(tester.widget<Text>(zoomLabel).data, endsWith('%'));
    expect(find.ancestor(of: zoomLabel, matching: find.byType(FittedBox)), findsNothing);
    final Finder slider = find.byType(Slider);
    expect(slider, findsOneWidget);
    expect(tester.getSize(slider).width, greaterThanOrEqualTo(60));
    final Slider sliderWidget = tester.widget<Slider>(slider);
    expect(sliderWidget.semanticFormatterCallback, isNotNull);
    expect(sliderWidget.semanticFormatterCallback!(0.5), 'Zoom: 50%');
    expect(find.byTooltip('Flashlight'), findsOneWidget);

    await unmountApp(tester);
  });

  testWidgets('scanner stays dark but follows the chosen accent colour', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard();
    await h.repo.setSetting(SettingKeys.appAccent, AppAccent.ocean.id);
    await tester.pumpWidget(
      wrapApp(
        h,
        const HomeShell(),
        overrides: [scannerControllerProvider.overrideWithValue(_FakeScannerController())],
      ),
    );
    for (int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 30));
    }
    await tester.tap(find.text('Scan'));
    for (int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 30));
    }

    final ThemeData scannerTheme = Theme.of(tester.element(find.byTooltip('Flashlight')));
    expect(scannerTheme.brightness, Brightness.dark);
    expect(
      scannerTheme.colorScheme.primary,
      AppTheme.dark(accent: AppAccent.ocean).colorScheme.primary,
    );
    expect(
      scannerTheme.colorScheme.primary,
      isNot(AppTheme.dark(accent: AppAccent.forest).colorScheme.primary),
    );
    await unmountApp(tester);
  });
}
