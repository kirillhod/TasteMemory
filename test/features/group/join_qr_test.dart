import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tastememory/core/sync_core/invite.dart';
import 'package:tastememory/features/group/join_group_screen.dart';
import 'package:tastememory/features/group/join_qr_screen.dart';
import 'package:tastememory/features/scanner/domain/scan_code.dart';

import '../../support/test_harness.dart';

const Invite _invite = Invite(
  groupId: '11111111-1111-4111-8111-111111111111',
  groupName: 'Семья',
  key: '0123456789abcdef0123456789abcdef',
);

void main() {
  setUpTestHarness();

  Future<TestHarness> prepare(WidgetTester tester) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    return h;
  }

  testWidgets('join by QR screen picks an invite QR image from the gallery', (
    WidgetTester tester,
  ) async {
    final TestHarness h = await prepare(tester);
    h.gallery.nextPath = '/tmp/invite-screenshot.png';
    h.imageDecoder.nextCodes = <ScannedCode>[
      ScannedCode(
        value: _invite.toUri().toString(),
        format: BarcodeFormat.qrCode,
        capturedAt: DateTime.utc(2026, 12, 27),
      ),
    ];

    await tester.pumpWidget(wrapApp(h, const JoinQrScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Выбрать изображение из галереи'));
    await tester.pumpAndSettle();

    expect(h.gallery.calls, 1);
    expect(h.imageDecoder.lastPath, '/tmp/invite-screenshot.png');
    expect(find.byType(JoinGroupScreen), findsOneWidget);
    expect(find.text('Семья'), findsOneWidget);
    await unmountApp(tester);
  });

  testWidgets('image without an invite QR shows an honest message', (
    WidgetTester tester,
  ) async {
    final TestHarness h = await prepare(tester);
    h.gallery.nextPath = '/tmp/product.png';
    h.imageDecoder.nextCodes = <ScannedCode>[
      ScannedCode(
        value: '04605825007430',
        format: BarcodeFormat.ean13,
        capturedAt: DateTime.utc(2026, 12, 27),
      ),
    ];

    await tester.pumpWidget(wrapApp(h, const JoinQrScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Выбрать изображение из галереи'));
    await tester.pumpAndSettle();

    expect(find.byType(JoinGroupScreen), findsNothing);
    expect(find.text('На изображении не найдено QR-приглашение'), findsOneWidget);
    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('empty image shows the no-code message', (WidgetTester tester) async {
    final TestHarness h = await prepare(tester);
    h.gallery.nextPath = '/tmp/empty.png';
    h.imageDecoder.nextCodes = const <ScannedCode>[];

    await tester.pumpWidget(wrapApp(h, const JoinQrScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Выбрать изображение из галереи'));
    await tester.pumpAndSettle();
    expect(find.text('На изображении не найден штрихкод или QR-код'), findsOneWidget);
    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('saved invite file opens the join screen', (WidgetTester tester) async {
    final TestHarness h = await prepare(tester);
    h.files.nextImportName = 'tastememory-invite-20261227-1200.json';
    h.files.nextImportContent = jsonEncode(_invite.toJson());

    await tester.pumpWidget(wrapApp(h, const JoinQrScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Открыть файл приглашения'));
    await tester.pumpAndSettle();
    expect(find.byType(JoinGroupScreen), findsOneWidget);
    expect(find.text('Семья'), findsOneWidget);
    await unmountApp(tester);
  });

  testWidgets('non-invite file is refused with a clear message', (
    WidgetTester tester,
  ) async {
    final TestHarness h = await prepare(tester);
    h.files.nextImportName = 'document.json';
    h.files.nextImportContent = '{"hello":"world"}';

    await tester.pumpWidget(wrapApp(h, const JoinQrScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Открыть файл приглашения'));
    await tester.pumpAndSettle();
    expect(find.byType(JoinGroupScreen), findsNothing);
    expect(find.text('Это не файл приглашения TasteMemory'), findsOneWidget);
    await drainSnackBars(tester);
    await unmountApp(tester);
  });
}
