import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tastememory/features/group/join_group_screen.dart';
import 'package:tastememory/features/scanner/application/scanner_providers.dart';
import 'package:tastememory/features/scanner/domain/scan_code.dart';
import 'package:tastememory/features/shell/home_shell.dart';
import 'package:tastememory/features/shell/home_tab.dart';
import 'package:tastememory/features/verdict/presentation/product_card_screen.dart';

import '../../support/test_harness.dart';

class _FakeScannerController extends MobileScannerController {
  _FakeScannerController() : super(autoStart: false);

  @override
  Future<void> start({CameraFacing? cameraDirection, CameraLensType? cameraLensType}) async {}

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

  testWidgets('normal scanner decodes a product barcode from a gallery image', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    await h.repo.quickAddProduct(gtin14: '04605825007430', name: 'Йогурт');
    h.gallery.nextPath = '/tmp/barcode.png';
    h.imageDecoder.nextCodes = <ScannedCode>[
      ScannedCode(
        value: '04605825007430',
        format: BarcodeFormat.ean13,
        capturedAt: DateTime.utc(2026, 12, 27),
      ),
    ];

    await tester.pumpWidget(
      wrapApp(
        h,
        const HomeShell(),
        overrides: [scannerControllerProvider.overrideWithValue(_FakeScannerController())],
      ),
    );
    await _pumpShell(tester);
    await tester.tap(find.text('Скан'));
    await _pumpShell(tester);

    await tester.tap(find.byKey(const ValueKey<String>('scannerGalleryButton')));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(h.gallery.calls, 1);
    expect(h.imageDecoder.lastPath, '/tmp/barcode.png');
    expect(find.byType(ProductCardScreen), findsOneWidget);
    expect(find.text('Йогурт'), findsWidgets);
    await unmountApp(tester);
  });

  testWidgets('invite mode replaces product controls and joins from a gallery invite QR', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);

    await tester.pumpWidget(
      wrapApp(
        h,
        const HomeShell(),
        overrides: [scannerControllerProvider.overrideWithValue(_FakeScannerController())],
      ),
    );
    await _pumpShell(tester);
    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(HomeShell)),
    );
    container.read(scannerPurposeProvider.notifier).set(ScannerPurpose.invite);
    container.read(homeTabProvider.notifier).select(HomeTab.scan);
    await _pumpShell(tester);

    const String inviteUri =
        'tastememory://invite?v=1&group_id=11111111-1111-4111-8111-111111111111&name=%D0%A1%D0%B5%D0%BC%D1%8C%D1%8F&key=0123456789abcdef0123456789abcdef';
    h.gallery.nextPath = '/tmp/invite.png';
    h.imageDecoder.nextCodes = <ScannedCode>[
      ScannedCode(
        value: inviteUri,
        format: BarcodeFormat.qrCode,
        capturedAt: DateTime.utc(2026, 12, 27),
      ),
    ];

    expect(find.text('Вручную'), findsNothing);
    expect(find.text('Ввести код'), findsNothing);
    expect(find.text('Из галереи'), findsOneWidget);

    await tester.tap(find.text('Из галереи'));
    await _pumpShell(tester);
    expect(find.text('Приглашение в группу'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Войти'));
    await _pumpShell(tester);
    expect(find.byType(JoinGroupScreen), findsOneWidget);
    expect(container.read(scannerPurposeProvider), ScannerPurpose.product);
    await unmountApp(tester);
  });
}
