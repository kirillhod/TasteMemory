import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/features/scanner/domain/scanner_wake_policy.dart';

void main() {
  test('default wake grace is inside the owner-approved 10-15 s window', () {
    expect(kScannerWakeGrace, greaterThanOrEqualTo(const Duration(seconds: 10)));
    expect(kScannerWakeGrace, lessThanOrEqualTo(const Duration(seconds: 15)));
  });

  testWidgets('camera stays off at launch until the scan tab becomes active', (WidgetTester tester) async {
    int wakes = 0;
    int sleeps = 0;
    final ScannerWakePolicy policy = ScannerWakePolicy(
      grace: kScannerWakeGrace,
      onWake: () => wakes++,
      onSleep: () => sleeps++,
    );

    policy.setActive(false);
    await tester.pump(const Duration(seconds: 30));
    expect(wakes, 0);
    expect(sleeps, 0);
    expect(policy.isCameraWanted, isFalse);

    policy.setActive(true);
    expect(wakes, 1);
    expect(sleeps, 0);
    expect(policy.isCameraWanted, isTrue);
    policy.dispose();
  });

  testWidgets('leaving the scan tab sleeps the camera after the grace period', (WidgetTester tester) async {
    int wakes = 0;
    int sleeps = 0;
    final ScannerWakePolicy policy = ScannerWakePolicy(
      grace: const Duration(seconds: 12),
      onWake: () => wakes++,
      onSleep: () => sleeps++,
    );

    policy.setActive(true);
    policy.setActive(false);

    await tester.pump(const Duration(seconds: 11));
    expect(sleeps, 0);
    expect(policy.isCameraWanted, isTrue);

    await tester.pump(const Duration(seconds: 2));
    expect(sleeps, 1);
    expect(wakes, 1);
    expect(policy.isCameraWanted, isFalse);

    policy.setActive(true);
    expect(wakes, 2);
    expect(sleeps, 1);
    policy.dispose();
  });

  testWidgets('quick return within the grace keeps the camera warm without restart', (WidgetTester tester) async {
    int wakes = 0;
    int sleeps = 0;
    final ScannerWakePolicy policy = ScannerWakePolicy(
      grace: const Duration(seconds: 12),
      onWake: () => wakes++,
      onSleep: () => sleeps++,
    );

    policy.setActive(true);
    policy.setActive(false);
    await tester.pump(const Duration(seconds: 5));
    policy.setActive(true);
    await tester.pump(const Duration(seconds: 20));
    expect(wakes, 1);
    expect(sleeps, 0);
    expect(policy.isCameraWanted, isTrue);

    policy.setActive(false);
    await tester.pump(const Duration(seconds: 12));
    expect(sleeps, 1);
    policy.dispose();
  });

  testWidgets('background sleeps immediately and resume wakes only an active scan tab', (WidgetTester tester) async {
    int wakes = 0;
    int sleeps = 0;
    final ScannerWakePolicy policy = ScannerWakePolicy(
      grace: const Duration(seconds: 12),
      onWake: () => wakes++,
      onSleep: () => sleeps++,
    );

    policy.setActive(true);
    policy.setBackgrounded(true);
    expect(sleeps, 1);

    policy.setBackgrounded(false);
    expect(wakes, 2);
    expect(policy.isCameraWanted, isTrue);

    policy.setActive(false);
    await tester.pump(const Duration(seconds: 3));
    expect(sleeps, 1);
    policy.setBackgrounded(true);
    expect(sleeps, 2);
    policy.setBackgrounded(false);
    await tester.pump(const Duration(seconds: 20));
    expect(wakes, 2);
    expect(policy.isCameraWanted, isFalse);

    policy.setActive(true);
    expect(wakes, 3);
    policy.dispose();
  });

  testWidgets('a route above the shell sleeps the camera immediately and wakes it on return', (
    WidgetTester tester,
  ) async {
    int wakes = 0;
    int sleeps = 0;
    final ScannerWakePolicy policy = ScannerWakePolicy(
      grace: const Duration(seconds: 12),
      onWake: () => wakes++,
      onSleep: () => sleeps++,
    );

    policy.setActive(true);
    expect(wakes, 1);
    policy.setRouteCovered(true);
    expect(sleeps, 1);
    await tester.pump(const Duration(seconds: 20));
    expect(wakes, 1);

    policy.setRouteCovered(false);
    expect(wakes, 2);
    expect(policy.isCameraWanted, isTrue);

    // Covered while the tab is inactive: uncovering does not start the camera.
    policy.setActive(false);
    policy.setRouteCovered(true);
    policy.setRouteCovered(false);
    await tester.pump(const Duration(seconds: 20));
    expect(wakes, 2);
    expect(policy.isCameraWanted, isFalse);
    policy.dispose();
  });

  testWidgets('dispose cancels a pending sleep timer', (WidgetTester tester) async {
    int sleeps = 0;
    final ScannerWakePolicy policy = ScannerWakePolicy(
      grace: const Duration(seconds: 12),
      onWake: () {},
      onSleep: () => sleeps++,
    );

    policy.setActive(true);
    policy.setActive(false);
    policy.dispose();
    await tester.pump(const Duration(seconds: 20));
    expect(sleeps, 0);
  });
}
