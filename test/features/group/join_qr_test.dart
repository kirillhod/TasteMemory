import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tastememory/core/sync_core/invite.dart';
import 'package:tastememory/features/group/family_empty_state.dart';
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

  test('Invite.tryParseText extracts an invite from a shared message', () {
    final String link = _invite.toUri().toString();
    final Invite? fromMessage = Invite.tryParseText(
      'Приглашаю в группу «Семья» в TasteMemory.\n\n$link',
    );
    expect(fromMessage?.groupId, _invite.groupId);
    expect(fromMessage?.groupName, _invite.groupName);
    expect(Invite.tryParseText('$link.'), isNotNull);
    expect(Invite.tryParseText('просто текст без ссылки'), isNull);
  });

  testWidgets('Family empty state exposes Join and Paste link actions', (
    WidgetTester tester,
  ) async {
    final TestHarness h = await prepare(tester);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        if (call.method == 'Clipboard.getData') {
          return <String, dynamic>{'text': _invite.toUri().toString()};
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await tester.pumpWidget(wrapApp(h, const FamilyEmptyState()));
    await tester.pumpAndSettle();
    expect(find.text('Присоединиться'), findsOneWidget);
    expect(find.text('Вставить ссылку'), findsOneWidget);

    await tester.tap(find.text('Вставить ссылку'));
    await tester.pumpAndSettle();
    expect(find.byType(JoinGroupScreen), findsOneWidget);
    await unmountApp(tester);
  });

  testWidgets('Paste link from a clipboard message opens the join screen', (
    WidgetTester tester,
  ) async {
    final TestHarness h = await prepare(tester);
    final String shared = 'Приглашаю в группу «Семья» в TasteMemory.\n\n${_invite.toUri()}';
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        if (call.method == 'Clipboard.getData') {
          return <String, dynamic>{'text': shared};
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await tester.pumpWidget(wrapApp(h, const JoinQrScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Вставить ссылку'));
    await tester.pumpAndSettle();
    expect(find.byType(JoinGroupScreen), findsOneWidget);
    expect(find.text('Семья'), findsOneWidget);
    await unmountApp(tester);
  });

  testWidgets('Paste with invalid text opens a dialog with an error and accepts a manual link', (
    WidgetTester tester,
  ) async {
    final TestHarness h = await prepare(tester);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        if (call.method == 'Clipboard.getData') {
          return <String, dynamic>{'text': 'просто текст'};
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await tester.pumpWidget(wrapApp(h, const JoinQrScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Вставить ссылку'));
    await tester.pumpAndSettle();
    expect(find.text('Вставьте ссылку-приглашение'), findsOneWidget);

    await tester.tap(find.text('Открыть'));
    await tester.pumpAndSettle();
    expect(find.text('В тексте нет ссылки-приглашения TasteMemory'), findsOneWidget);

    await tester.enterText(find.byType(TextField), _invite.toUri().toString());
    await tester.pump();
    await tester.tap(find.text('Открыть'));
    await tester.pumpAndSettle();
    expect(find.byType(JoinGroupScreen), findsOneWidget);
    await unmountApp(tester);
  });
}
