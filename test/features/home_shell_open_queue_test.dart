import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tastememory/core/files/opened_file.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/export_format.dart';
import 'package:tastememory/features/group/import_preview_screen.dart';
import 'package:tastememory/features/scanner/application/scanner_providers.dart';
import 'package:tastememory/features/shell/home_shell.dart';

import '../support/test_harness.dart';

const String _gtin = '04605825007430';
const String _backupName = 'tastememory-personal-backup-20261224-1200.json';

class _FakeScannerController extends MobileScannerController {
  _FakeScannerController() : super(autoStart: false);

  @override
  Future<void> start({CameraFacing? cameraDirection, CameraLensType? cameraLensType}) async {}

  @override
  Future<void> stop() async {}
}

void main() {
  setUpAll(setUpTestHarness);

  Future<void> pumpFrames(WidgetTester tester) async {
    for (int i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 40));
    }
  }

  testWidgets('a second opened file arriving during preview is processed after it closes', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product p = await h.repo.quickAddProduct(gtin14: _gtin, name: 'Milk');
    await h.repo.putVerdict(
      productRef: p.ref,
      space: Space.personal,
      value: VerdictValue.buy,
    );
    final ExportBundle backup = await h.repo.buildPersonalBackupBundle();
    final Uint8List bytes = Uint8List.fromList(utf8.encode(encodeExportBundle(backup)));

    await tester.pumpWidget(
      wrapApp(
        h,
        const HomeShell(),
        overrides: [scannerControllerProvider.overrideWithValue(_FakeScannerController())],
      ),
    );
    await pumpFrames(tester);

    final OpenedFilePayload payload = OpenedFilePayload(
      status: OpenedFileStatus.ok,
      name: _backupName,
      bytes: bytes,
    );
    h.openedFiles.enqueue(payload, notify: true);
    await pumpFrames(tester);
    await settleDatabase(tester);
    expect(find.byType(ImportPreviewScreen), findsOneWidget);
    final int takesAfterFirst = h.openedFiles.takeCalls;

    // Second VIEW intent while the preview route is open.
    h.openedFiles.enqueue(payload, notify: true);
    await tester.pump();
    expect(h.openedFiles.takeCalls, takesAfterFirst);

    await tester.pageBack();
    await pumpFrames(tester);
    await settleDatabase(tester);
    expect(h.openedFiles.takeCalls, takesAfterFirst + 1);
    expect(find.byType(ImportPreviewScreen), findsOneWidget);

    await tester.pageBack();
    await pumpFrames(tester);
    await unmountApp(tester);
  });
}
