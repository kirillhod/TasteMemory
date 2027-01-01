import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/features/group/join_pairing_screen.dart';
import 'package:tastememory/features/group/sync_now_screen.dart';

import '../support/test_harness.dart';

void main() {
  setUpAll(setUpTestHarness);

  testWidgets('Sync now stops the LAN service it started when leaving in Personal', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Me', withFamily: true);
    await h.repo.createGroup(name: 'Family');
    await h.repo.setActiveSpace(Space.personal);

    await tester.pumpWidget(wrapApp(h, const SyncNowScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(h.lan.startCalls, 1);
    expect(h.lan.isRunning, isTrue);

    await unmountApp(tester);
    await tester.pump();
    expect(h.lan.isRunning, isFalse);
    expect(h.lan.stopCalls, 1);
  });

  testWidgets('Join pairing stops the LAN service it started when leaving', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(name: 'Me', withFamily: true);
    final GroupManifest manifest = await h.repo.createGroup(name: 'Family');
    await h.repo.setActiveSpace(Space.personal);

    await tester.pumpWidget(wrapApp(h, JoinPairingScreen(manifest: manifest)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(h.lan.startCalls, 1);
    expect(h.lan.isRunning, isTrue);

    await unmountApp(tester);
    await tester.pump();
    expect(h.lan.isRunning, isFalse);
    expect(h.lan.stopCalls, 1);
  });
}
