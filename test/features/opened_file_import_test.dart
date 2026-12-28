import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tastememory/core/files/opened_file.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/export_format.dart';
import 'package:tastememory/core/sync_core/invite.dart';
import 'package:tastememory/features/group/import_preview_screen.dart';
import 'package:tastememory/features/group/join_group_screen.dart';
import 'package:tastememory/features/scanner/application/scanner_providers.dart';
import 'package:tastememory/features/shell/home_shell.dart';

import '../support/test_harness.dart';

class _FakeScannerController extends MobileScannerController {
  _FakeScannerController() : super(autoStart: false);

  @override
  Future<void> start({
    CameraFacing? cameraDirection,
    CameraLensType? cameraLensType,
  }) async {}

  @override
  Future<void> stop() async {}
}

Future<void> _pumpShell(WidgetTester tester, {int frames = 16}) async {
  for (int i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  setUpTestHarness();

  Future<(TestHarness, Uint8List)> prepareBackup() async {
    final TestHarness h = TestHarness();
    await h.onboard(withFamily: false);
    final Product product =
        await h.repo.quickAddProduct(gtin14: '04605825007430', name: 'Йогурт');
    await h.repo.putVerdict(
      productRef: product.ref,
      space: Space.personal,
      value: VerdictValue.buy,
    );
    final ExportBundle bundle = await h.repo.buildPersonalBackupBundle();
    return (
      h,
      Uint8List.fromList(utf8.encode(encodeExportBundle(bundle))),
    );
  }

  testWidgets('opened export file at launch goes to the import preview (ADR-045)', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final (TestHarness h, Uint8List bytes) = await prepareBackup();
    addTearDown(h.close);
    h.openedFiles.enqueue(
      OpenedFilePayload(
        status: OpenedFileStatus.ok,
        name: 'tastememory-personal-backup-20261225-1200.json',
        bytes: bytes,
      ),
    );

    await tester.pumpWidget(
      wrapApp(
        h,
        const HomeShell(),
        overrides: [
          scannerControllerProvider.overrideWithValue(_FakeScannerController()),
        ],
      ),
    );
    await _pumpShell(tester);
    expect(h.openedFiles.takeCalls, greaterThanOrEqualTo(1));
    expect(find.byType(ImportPreviewScreen), findsOneWidget);
    expect(find.textContaining('tastememory-personal-backup-20261225-1200.json'), findsOneWidget);
    await unmountApp(tester);
  });

  testWidgets('opened file arriving while the app is running is handled on notify (ADR-045)', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final (TestHarness h, Uint8List bytes) = await prepareBackup();
    addTearDown(h.close);

    await tester.pumpWidget(
      wrapApp(
        h,
        const HomeShell(),
        overrides: [
          scannerControllerProvider.overrideWithValue(_FakeScannerController()),
        ],
      ),
    );
    await _pumpShell(tester);
    expect(find.byType(ImportPreviewScreen), findsNothing);

    h.openedFiles.enqueue(
      OpenedFilePayload(
        status: OpenedFileStatus.ok,
        name: 'tastememory-personal-backup-20261225-1200.json',
        bytes: bytes,
      ),
      notify: true,
    );
    await _pumpShell(tester);
    expect(find.byType(ImportPreviewScreen), findsOneWidget);
    await unmountApp(tester);
  });

  testWidgets('foreign file name is refused before any import (ADR-045)', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final (TestHarness h, Uint8List bytes) = await prepareBackup();
    addTearDown(h.close);
    h.openedFiles.enqueue(
      OpenedFilePayload(
        status: OpenedFileStatus.ok,
        name: 'random.zip',
        bytes: bytes,
      ),
    );

    await tester.pumpWidget(
      wrapApp(
        h,
        const HomeShell(),
        overrides: [
          scannerControllerProvider.overrideWithValue(_FakeScannerController()),
        ],
      ),
    );
    await _pumpShell(tester);
    expect(find.byType(ImportPreviewScreen), findsNothing);
    expect(find.text('Import is not possible'), findsOneWidget);
    expect(find.textContaining('This is not a TasteMemory export file'), findsOneWidget);
    await unmountApp(tester);
  });

  testWidgets('opened invite file JSON opens the join group screen (ADR-053)', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    const Invite invite = Invite(
      groupId: '11111111-1111-4111-8111-111111111111',
      groupName: 'Семья',
      key: '0123456789abcdef0123456789abcdef',
    );
    h.openedFiles.enqueue(
      OpenedFilePayload(
        status: OpenedFileStatus.ok,
        name: 'tastememory-invite-20261227-1200.json',
        bytes: Uint8List.fromList(utf8.encode(jsonEncode(invite.toJson()))),
      ),
    );

    await tester.pumpWidget(
      wrapApp(
        h,
        const HomeShell(),
        overrides: [
          scannerControllerProvider.overrideWithValue(_FakeScannerController()),
        ],
      ),
    );
    await _pumpShell(tester);
    expect(find.byType(JoinGroupScreen), findsOneWidget);
    expect(find.text('Семья'), findsOneWidget);
    await unmountApp(tester);
  });
}
