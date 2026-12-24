import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:mytaste/features/scanner/domain/basket_benchmark.dart';
import 'package:mytaste/features/scanner/domain/scan_code.dart';

void main() {
  final DateTime t0 = DateTime(2026, 12, 24, 12);
  DateTime at(int ms) => t0.add(Duration(milliseconds: ms));

  ScannedCode ean13(String value, int ms) =>
      ScannedCode(value: value, format: BarcodeFormat.ean13, capturedAt: at(ms));

  group('BasketState flow', () {
    test('starts idle with nothing scored', () {
      const BasketState state = BasketState();

      expect(state.target, 50);
      expect(state.phase, BasketPhase.idle);
      expect(state.nextPosition, 1);
      expect(state.canStartPosition, isTrue);
      expect(state.isAiming, isFalse);
      expect(state.isFinished, isFalse);
      expect(state.results, isEmpty);
      expect(state.lastResult, isNull);
      expect(state.summary.total, 0);
      expect(state.summary.hitRate, 0);
      expect(state.summary.hasLatencyStats, isFalse);
      expect(state.elapsedWhileAiming(t0), isNull);
    });

    test('startAim begins timing only once and ignores stray decodes', () {
      final BasketState aiming = const BasketState().startAim(t0);

      expect(aiming.phase, BasketPhase.aiming);
      expect(aiming.isAiming, isTrue);
      expect(aiming.canStartPosition, isFalse);
      expect(aiming.aimStartedAtMs, t0.millisecondsSinceEpoch);
      expect(aiming.nextPosition, 1);
      expect(aiming.elapsedWhileAiming(at(150)), 150);

      // Second tap while aiming is a no-op: the timer is not restarted.
      final BasketState again = aiming.startAim(at(100));
      expect(again.aimStartedAtMs, aiming.aimStartedAtMs);
    });

    test('decodes while not aiming are ignored', () {
      const BasketState idle = BasketState();
      expect(idle.recordBarcode(ean13('4607034110019', 10), at(10)), same(idle));

      final BasketState hit = idle
          .startAim(t0)
          .recordBarcode(ean13('4607034110019', 420), at(420));
      // A repeated frame after the hit must not add a second result.
      expect(hit.recordBarcode(ean13('4607034110019', 500), at(500)), same(hit));

      final BasketState finished = hit.finish();
      expect(finished.recordBarcode(ean13('5449000000996', 600), at(600)), same(finished));
    });

    test('first decode after startAim is a hit with tap → decode latency', () {
      final BasketState state = const BasketState()
          .startAim(t0)
          .recordBarcode(
            ScannedCode(
              value: '4607034110019',
              format: BarcodeFormat.ean13,
              capturedAt: at(420),
            ),
            at(420),
          );

      expect(state.phase, BasketPhase.hit);
      expect(state.results, hasLength(1));
      expect(state.nextPosition, 2);
      expect(state.canStartPosition, isTrue);
      expect(state.aimStartedAtMs, isNull);

      final BasketResult result = state.lastResult!;
      expect(result.position, 1);
      expect(result.hit, isTrue);
      expect(result.latencyMs, 420);
      expect(result.code, '4607034110019');
      expect(result.formatLabel, 'EAN-13');
    });

    test('manual entries never count as camera hits', () {
      final BasketState aiming = const BasketState().startAim(t0);
      final BasketState after = aiming.recordBarcode(
        ScannedCode.manual(value: '05449000000996', capturedAt: at(50)),
        at(50),
      );
      expect(after, same(aiming));
    });

    test('recordMiss records a miss only while aiming', () {
      const BasketState idle = BasketState();
      expect(idle.recordMiss(), same(idle));

      final BasketState state = idle.startAim(t0).recordMiss();

      expect(state.phase, BasketPhase.miss);
      expect(state.results, hasLength(1));
      expect(state.lastResult!.position, 1);
      expect(state.lastResult!.hit, isFalse);
      expect(state.lastResult!.latencyMs, isNull);
      expect(state.lastResult!.code, isNull);
      expect(state.nextPosition, 2);
    });

    test('finish ends the run early and drops an unfinished aim', () {
      BasketState state = const BasketState(target: 5)
          .startAim(t0)
          .recordBarcode(ean13('1', 100), at(100))
          .startAim(at(200))
          .recordMiss()
          .startAim(at(300));
      expect(state.isAiming, isTrue);

      final BasketState finished = state.finish();
      expect(finished.phase, BasketPhase.finished);
      expect(finished.isFinished, isTrue);
      expect(finished.results, hasLength(2));
      expect(finished.nextPosition, 3);
      expect(finished.canStartPosition, isFalse);
      expect(finished.aimStartedAtMs, isNull);

      // Further transitions are ignored.
      expect(finished.finish(), same(finished));
      expect(finished.startAim(at(400)), same(finished));
      expect(finished.recordMiss(), same(finished));
    });

    test('finishing from idle is a no-op', () {
      const BasketState idle = BasketState();
      expect(idle.finish(), same(idle));
    });

    test('reaching the target finishes the run automatically', () {
      BasketState state = const BasketState(target: 3);
      state = state.startAim(t0).recordBarcode(ean13('a', 100), at(100));
      state = state.startAim(at(200)).recordMiss();
      expect(state.isFinished, isFalse);
      state = state.startAim(at(300)).recordBarcode(ean13('b', 650), at(650));

      expect(state.phase, BasketPhase.finished);
      expect(state.results, hasLength(3));
      expect(state.canStartPosition, isFalse);
      expect(state.lastResult!.position, 3);
      expect(state.lastResult!.latencyMs, 350);
    });

    test('reaching the target with a miss also finishes the run', () {
      BasketState state = const BasketState(target: 1).startAim(t0);
      state = state.recordMiss();
      expect(state.phase, BasketPhase.finished);
    });

    test('reset keeps the target and clears everything else', () {
      final BasketState state = const BasketState(target: 10)
          .startAim(t0)
          .recordMiss()
          .reset();

      expect(state.target, 10);
      expect(state.phase, BasketPhase.idle);
      expect(state.results, isEmpty);
      expect(state.lastResult, isNull);
      expect(state.aimStartedAtMs, isNull);
    });

    test('latency is clamped when the wall clock jumps backwards', () {
      final BasketState state = const BasketState()
          .startAim(at(1000))
          .recordBarcode(ean13('a', 500), at(500));
      expect(state.lastResult!.latencyMs, 0);
    });

    test('elapsedWhileAiming is clamped at zero for a backwards clock', () {
      final BasketState aiming = const BasketState().startAim(at(1000));
      expect(aiming.elapsedWhileAiming(at(400)), 0);
    });
  });

  group('BasketSummary statistics', () {
    BasketResult hit(int position, int latency) =>
        BasketResult(position: position, hit: true, latencyMs: latency);
    BasketResult miss(int position) =>
        BasketResult(position: position, hit: false);

    test('computes hit rate and latency percentiles over hits only', () {
      final BasketSummary summary = BasketSummary.fromResults(<BasketResult>[
        hit(1, 100),
        miss(2),
        hit(3, 200),
        hit(4, 300),
        hit(5, 400),
        hit(6, 1000),
        miss(7),
      ]);

      expect(summary.total, 7);
      expect(summary.hits, 5);
      expect(summary.misses, 2);
      expect(summary.hitRate, closeTo(5 / 7, 1e-9));
      expect(summary.meanMs, 400);
      expect(summary.medianMs, 300);
      // Nearest-rank p90 of 5 samples = the largest sample.
      expect(summary.p90Ms, 1000);
      expect(summary.minMs, 100);
      expect(summary.maxMs, 1000);
      expect(summary.hasLatencyStats, isTrue);
    });

    test('median of an even number of samples is the mean of the middle two', () {
      final BasketSummary summary = BasketSummary.fromResults(<BasketResult>[
        hit(1, 400),
        hit(2, 100),
        hit(3, 300),
        hit(4, 200),
      ]);
      expect(summary.medianMs, 250);
      expect(summary.meanMs, 250);
      // ceil(0.9 * 4) - 1 = 3 → largest sample.
      expect(summary.p90Ms, 400);
    });

    test('p90 uses nearest rank for 10 and 20 samples', () {
      final BasketSummary ten = BasketSummary.fromResults(<BasketResult>[
        for (var i = 1; i <= 10; i++) hit(i, i * 100),
      ]);
      // ceil(0.9 * 10) - 1 = 8 → 9th sample = 900.
      expect(ten.p90Ms, 900);
      expect(ten.medianMs, 550);

      final BasketSummary twenty = BasketSummary.fromResults(<BasketResult>[
        for (var i = 1; i <= 20; i++) hit(i, i * 10),
      ]);
      // ceil(0.9 * 20) - 1 = 17 → 18th sample = 180.
      expect(twenty.p90Ms, 180);
    });

    test('single hit', () {
      final BasketSummary summary = BasketSummary.fromResults(<BasketResult>[
        hit(1, 350),
      ]);
      expect(summary.meanMs, 350);
      expect(summary.medianMs, 350);
      expect(summary.p90Ms, 350);
      expect(summary.minMs, 350);
      expect(summary.maxMs, 350);
      expect(summary.hitRate, 1);
    });

    test('misses only: hit rate 0 and no latency stats', () {
      final BasketSummary summary = BasketSummary.fromResults(<BasketResult>[
        miss(1),
        miss(2),
      ]);
      expect(summary.total, 2);
      expect(summary.hits, 0);
      expect(summary.misses, 2);
      expect(summary.hitRate, 0);
      expect(summary.hasLatencyStats, isFalse);
      expect(summary.meanMs, isNull);
      expect(summary.medianMs, isNull);
      expect(summary.p90Ms, isNull);
      expect(summary.minMs, isNull);
      expect(summary.maxMs, isNull);
    });

    test('empty run', () {
      final BasketSummary summary = BasketSummary.fromResults(
        const <BasketResult>[],
      );
      expect(summary.total, 0);
      expect(summary.hitRate, 0);
      expect(summary.hasLatencyStats, isFalse);
    });

    test('state summary reflects its own results', () {
      final BasketState state = const BasketState(target: 4)
          .startAim(t0)
          .recordBarcode(ean13('a', 250), at(250))
          .startAim(at(1000))
          .recordMiss();
      final BasketSummary summary = state.summary;
      expect(summary.total, 2);
      expect(summary.hits, 1);
      expect(summary.hitRate, 0.5);
      expect(summary.meanMs, 250);
    });
  });

  test('default target is 50 positions (gate protocol)', () {
    expect(defaultBasketTarget, 50);
  });
}
