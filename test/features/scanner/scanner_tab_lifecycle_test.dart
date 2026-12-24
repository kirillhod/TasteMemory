import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tastememory/features/scanner/application/scanner_providers.dart';
import 'package:tastememory/features/scanner/presentation/scanner_tab.dart';
import 'package:tastememory/features/shell/home_shell.dart';

import '../../support/test_harness.dart';

class _FakeScannerController extends MobileScannerController {
  _FakeScannerController() : super(autoStart: false);

  int startCalls = 0;
  int stopCalls = 0;

  @override
  Future<void> start({CameraFacing? cameraDirection, CameraLensType? cameraLensType}) async {
    startCalls++;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
  }
}

void main() {
  setUpTestHarness();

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

    await tester.tap(find.text('Скан'));
    await tester.pump();
    expect(tester.widget<ScannerTab>(scannerTab).active, isTrue);
    expect(camera.startCalls, 1);

    await tester.tap(find.text('Товары'));
    await tester.pump();
    expect(tester.widget<ScannerTab>(scannerTab).active, isFalse);

    await tester.pump(const Duration(seconds: 11));
    expect(camera.stopCalls, 0);

    // Returning inside the grace period cancels the sleep timer.
    await tester.tap(find.text('Скан'));
    await tester.pump();
    expect(camera.startCalls, 1);
    expect(camera.stopCalls, 0);

    await tester.tap(find.text('Товары'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 12));
    expect(camera.stopCalls, 1);

    // After sleeping, opening the Scan tab again starts the camera again.
    await tester.tap(find.text('Скан'));
    await tester.pump();
    expect(camera.startCalls, 2);

    await unmountApp(tester);
  });
}
