import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'scan_code.dart';
import 'scan_formats.dart';

/// Number of positions in the Phase 0 basket benchmark (SPEC §10, gate).
const int defaultBasketTarget = 50;

enum BasketPhase {
  /// No position has been started yet (or the run was reset).
  idle,

  /// The tester has tapped "Start position"; waiting for the first decode.
  aiming,

  /// The last position was decoded (first aim hit).
  hit,

  /// The last position was marked as not recognised.
  miss,

  /// All positions are scored, or the tester finished the run early.
  finished,
}

/// Outcome of one basket position.
@immutable
class BasketResult {
  const BasketResult({
    required this.position,
    required this.hit,
    this.latencyMs,
    this.code,
    this.formatLabel,
  });

  /// 1-based position number in the run.
  final int position;

  /// Whether the product was decoded on the first aim.
  final bool hit;

  /// Milliseconds from "Start position" tap to the first accepted decode.
  /// Always `null` for a miss.
  final int? latencyMs;

  final String? code;
  final String? formatLabel;
}

/// Aggregate statistics of a basket run.
@immutable
class BasketSummary {
  const BasketSummary({
    required this.total,
    required this.hits,
    this.meanMs,
    this.medianMs,
    this.p90Ms,
    this.minMs,
    this.maxMs,
  });

  factory BasketSummary.fromResults(List<BasketResult> results) {
    final int hits = results.where((BasketResult r) => r.hit).length;
    final List<int> latencies = results
        .where((BasketResult r) => r.hit && r.latencyMs != null)
        .map((BasketResult r) => r.latencyMs!)
        .toList()
      ..sort();

    if (latencies.isEmpty) {
      return BasketSummary(total: results.length, hits: hits);
    }

    final int sum = latencies.fold<int>(0, (int a, int b) => a + b);
    final int middle = latencies.length ~/ 2;
    final int median = latencies.length.isOdd
        ? latencies[middle]
        : ((latencies[middle - 1] + latencies[middle]) / 2).round();
    // Nearest-rank p90: the smallest value with at least 90% of samples ≤ it.
    final int p90Index = ((0.9 * latencies.length).ceil() - 1).clamp(
      0,
      latencies.length - 1,
    );

    return BasketSummary(
      total: results.length,
      hits: hits,
      meanMs: (sum / latencies.length).round(),
      medianMs: median,
      p90Ms: latencies[p90Index],
      minMs: latencies.first,
      maxMs: latencies.last,
    );
  }

  final int total;
  final int hits;

  int get misses => total - hits;

  /// Share of positions decoded on the first aim, 0.0..1.0. Zero when empty.
  double get hitRate => total == 0 ? 0 : hits / total;

  /// Latency statistics over hits; all `null` when there are no hits.
  final int? meanMs;
  final int? medianMs;
  final int? p90Ms;
  final int? minMs;
  final int? maxMs;

  bool get hasLatencyStats => meanMs != null;
}

/// Immutable state of one basket benchmark run.
///
/// The benchmark protocol (docs/BENCHMARK.md): the tester aims at the product
/// first, then taps "Start position" and keeps the phone still. The first camera
/// decode after that tap is a first-aim hit; latency is tap → decode. If the
/// product is not decoded, the tester taps "Not recognised" (a miss).
@immutable
class BasketState {
  const BasketState({
    this.target = defaultBasketTarget,
    this.phase = BasketPhase.idle,
    this.aimStartedAtMs,
    this.results = const <BasketResult>[],
    this.lastResult,
  }) : assert(target > 0);

  final int target;
  final BasketPhase phase;

  /// Wall-clock milliseconds when the current position was started.
  final int? aimStartedAtMs;

  final List<BasketResult> results;

  /// Outcome of the position recorded last, if any.
  final BasketResult? lastResult;

  /// 1-based number of the next (or currently aimed) position.
  int get nextPosition => results.length + 1;

  bool get isAiming => phase == BasketPhase.aiming;

  bool get isFinished => phase == BasketPhase.finished;

  bool get canStartPosition =>
      !isAiming && !isFinished && results.length < target;

  BasketSummary get summary => BasketSummary.fromResults(results);

  /// Milliseconds since the current position was started, or `null` when not aiming.
  int? elapsedWhileAiming(DateTime now) {
    final int? startedAt = aimStartedAtMs;
    if (!isAiming || startedAt == null) {
      return null;
    }
    return math.max(0, now.millisecondsSinceEpoch - startedAt);
  }

  /// Starts timing the next position. No-op unless [canStartPosition].
  BasketState startAim(DateTime now) {
    if (!canStartPosition) {
      return this;
    }
    return BasketState(
      target: target,
      phase: BasketPhase.aiming,
      aimStartedAtMs: now.millisecondsSinceEpoch,
      results: results,
      lastResult: lastResult,
    );
  }

  /// Records a camera decode while aiming as a first-aim hit.
  ///
  /// Decodes that arrive while not aiming are ignored, as are manual entries.
  BasketState recordBarcode(ScannedCode code, DateTime now) {
    if (!isAiming || code.isManual) {
      return this;
    }
    final int startedAt = aimStartedAtMs ?? now.millisecondsSinceEpoch;
    final int elapsed = math.max(0, now.millisecondsSinceEpoch - startedAt);
    final BasketResult result = BasketResult(
      position: nextPosition,
      hit: true,
      latencyMs: elapsed,
      code: code.value,
      formatLabel: code.format == null ? null : scanFormatLabel(code.format!),
    );
    return _append(result);
  }

  /// Marks the current position as not recognised. No-op unless aiming.
  BasketState recordMiss() {
    if (!isAiming) {
      return this;
    }
    return _append(BasketResult(position: nextPosition, hit: false));
  }

  /// Ends the run early. A position that is still being aimed is dropped and
  /// not counted. Already recorded results are kept for the summary.
  BasketState finish() {
    if (phase == BasketPhase.idle || phase == BasketPhase.finished) {
      return this;
    }
    return BasketState(
      target: target,
      phase: BasketPhase.finished,
      results: results,
      lastResult: lastResult,
    );
  }

  BasketState reset() => BasketState(target: target);

  BasketState _append(BasketResult result) {
    final List<BasketResult> nextResults = List<BasketResult>.unmodifiable(
      <BasketResult>[...results, result],
    );
    final bool complete = nextResults.length >= target;
    return BasketState(
      target: target,
      phase: complete
          ? BasketPhase.finished
          : (result.hit ? BasketPhase.hit : BasketPhase.miss),
      results: nextResults,
      lastResult: result,
    );
  }
}
