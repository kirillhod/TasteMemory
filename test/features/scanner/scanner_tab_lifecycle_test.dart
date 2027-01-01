import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tastememory/features/scanner/application/scanner_providers.dart';
import 'package:tastememory/features/scanner/domain/scanner_frame.dart';
import 'package:tastememory/features/scanner/presentation/scanner_tab.dart';
import 'package:tastememory/features/shell/home_shell.dart';

import '../../support/test_harness.dart';

class _FakeScannerController extends MobileScannerController {
  _FakeScannerController() : super(autoStart: false);

  int startCalls = 0;
  int stopCalls = 0;
  Offset? lastFocus;

  void setPermissionDenied() {
    value = value.copyWith(
      isInitialized: true,
      isStarting: false,
      isRunning: false,
      error: const MobileScannerException(
        errorCode: MobileScannerErrorCode.permissionDenied,
      ),
    );
  }

  @override
  Future<void> start({CameraFacing? cameraDirection, CameraLensType? cameraLensType}) async {
    startCalls++;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
  }

  @override
  Future<void> setFocusPoint(Offset position) async {
    lastFocus = position;
  }
}

void main() {
  setUpTestHarness();

  testWidgets('bottom bar puts Scan in the centre, reachable by both thumbs (ADR-066)', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard();
    final _FakeScannerController camera = _FakeScannerController();

    await tester.pumpWidget(
      wrapApp(
        h,
        const HomeShell(),
        overrides: [scannerControllerProvider.overrideWithValue(camera)],
      ),
    );
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }

    final NavigationBar bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    final List<String?> labels = bar.destinations
        .map((Widget d) => (d as NavigationDestination).label)
        .toList();
    expect(labels, <String>['Products', 'To try', 'Scan', 'Lists', 'Group']);

    await tester.tap(find.text('Scan'));
    await tester.pump();
    expect(camera.startCalls, 1);

    await unmountApp(tester);
  });

  testWidgets('rotating to landscape switches to the rail without stopping the camera', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard();
    final _FakeScannerController camera = _FakeScannerController();

    await tester.pumpWidget(
      wrapApp(
        h,
        const HomeShell(),
        overrides: [scannerControllerProvider.overrideWithValue(camera)],
      ),
    );
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.tap(find.text('Scan'));
    await tester.pump();
    expect(camera.startCalls, 1);

    tester.view.physicalSize = const Size(800, 360);
    for (int i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(find.byType(NavigationRail), findsOneWidget);
    final Finder scannerTab = find.byType(ScannerTab, skipOffstage: false);
    expect(tester.widget<ScannerTab>(scannerTab).active, isTrue);
    expect(camera.stopCalls, 0);
    expect(camera.startCalls, 1);

    await unmountApp(tester);
  });

  testWidgets('HomeShell wakes the camera only on the Scan tab and sleeps after leaving', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard();
    final _FakeScannerController camera = _FakeScannerController();

    await tester.pumpWidget(
      wrapApp(
        h,
        const HomeShell(),
        overrides: [scannerControllerProvider.overrideWithValue(camera)],
      ),
    );
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }

    final Finder scannerTab = find.byType(ScannerTab, skipOffstage: false);
    expect(camera.startCalls, 0);
    expect(tester.widget<ScannerTab>(scannerTab).active, isFalse);

    await tester.tap(find.text('Scan'));
    await tester.pump();
    expect(tester.widget<ScannerTab>(scannerTab).active, isTrue);
    expect(camera.startCalls, 1);

    await tester.tap(find.text('Products'));
    await tester.pump();
    expect(tester.widget<ScannerTab>(scannerTab).active, isFalse);

    await tester.pump(const Duration(seconds: 12));
    expect(camera.stopCalls, 1);

    // After sleeping, opening the Scan tab again starts the camera again.
    await tester.tap(find.text('Scan'));
    await tester.pump();
    expect(camera.startCalls, 2);

    // Scanner window follows the drawn frame + small margin, and tap-to-focus
    // is handled by the app in widget-local coordinates.
    final Finder scannerFinder = find.byType(MobileScanner, skipOffstage: false);
    final Size scannerSize = tester.getSize(scannerFinder);
    final MobileScanner scannerWidget = tester.widget<MobileScanner>(scannerFinder);
    expect(scannerWidget.tapToFocus, isFalse);
    expect(scannerWidget.scanWindow, scannerScanWindow(scannerSize));
    expect(
      scannerWidget.scanWindow!.width,
      greaterThan(scannerOverlayWindow(scannerSize).width),
    );

    final Offset center = tester.getCenter(scannerFinder);
    await tester.tapAt(center);
    await tester.pump();
    expect(camera.lastFocus, isNotNull);
    expect(camera.lastFocus!.dx, closeTo(0.5, 0.01));
    expect(camera.lastFocus!.dy, closeTo(0.5, 0.01));

    await unmountApp(tester);
  });

  testWidgets('pushing a route above the shell sleeps the camera and resumes on return', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard();
    final _FakeScannerController camera = _FakeScannerController();

    await tester.pumpWidget(
      wrapApp(
        h,
        const HomeShell(),
        overrides: [scannerControllerProvider.overrideWithValue(camera)],
      ),
    );
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.tap(find.text('Scan'));
    await tester.pump();
    expect(camera.startCalls, 1);

    final BuildContext shellContext = tester.element(find.byType(ScannerTab));
    unawaited(
      Navigator.of(shellContext).push(
        MaterialPageRoute<void>(
          builder: (BuildContext _) => const Scaffold(body: Text('Overlay route')),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Overlay route'), findsOneWidget);
    expect(camera.stopCalls, 1);
    expect(camera.startCalls, 1);

    Navigator.of(shellContext).pop();
    for (int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 80));
    }
    expect(find.text('Overlay route'), findsNothing);
    expect(camera.startCalls, 2);
    await unmountApp(tester);
  });

  testWidgets('permission denial is not re-requested on app resume (no dialog loop)', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard();
    final _FakeScannerController camera = _FakeScannerController();

    await tester.pumpWidget(
      wrapApp(
        h,
        const HomeShell(),
        overrides: [scannerControllerProvider.overrideWithValue(camera)],
      ),
    );
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.tap(find.text('Scan'));
    await tester.pump();
    expect(camera.startCalls, 1);

    // The system permission dialog makes the app inactive; denying it leaves
    // the controller in the permissionDenied state before the app resumes.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    camera.setPermissionDenied();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(camera.startCalls, 1);
    expect(camera.stopCalls, greaterThanOrEqualTo(1));

    await unmountApp(tester);
  });
}
