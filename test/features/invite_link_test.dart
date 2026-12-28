import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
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

const String _inviteLink =
    'tastememory://invite?v=1&group_id=11111111-1111-4111-8111-111111111111&name=%D0%A1%D0%B5%D0%BC%D1%8C%D1%8F&key=0123456789abcdef0123456789abcdef';

const String _webInviteLink =
    'https://kirillhod.github.io/TasteMemory/#v=1&group_id=11111111-1111-4111-8111-111111111111&name=%D0%A1%D0%B5%D0%BC%D1%8C%D1%8F&key=0123456789abcdef0123456789abcdef';

void main() {
  setUpTestHarness();

  testWidgets('invite link at launch opens the join group screen', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    h.inviteLinks.enqueue(_inviteLink);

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
    expect(h.inviteLinks.takeCalls, greaterThanOrEqualTo(1));
    expect(find.byType(JoinGroupScreen), findsOneWidget);
    expect(find.text('Семья'), findsOneWidget);
    await unmountApp(tester);
  });

  testWidgets('invite link arriving while running is handled on notify', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);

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
    expect(find.byType(JoinGroupScreen), findsNothing);

    h.inviteLinks.enqueue(_inviteLink, notify: true);
    await _pumpShell(tester);
    expect(find.byType(JoinGroupScreen), findsOneWidget);
    await unmountApp(tester);
  });

  testWidgets('HTTPS App Link invite opens the join group screen', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    h.inviteLinks.enqueue(_webInviteLink);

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

  testWidgets('malformed invite link is ignored', (WidgetTester tester) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    h.inviteLinks.enqueue('tastememory://invite?group_id=only');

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
    expect(find.byType(JoinGroupScreen), findsNothing);
    await unmountApp(tester);
  });
}
