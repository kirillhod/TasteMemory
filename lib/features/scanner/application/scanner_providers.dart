import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../domain/basket_benchmark.dart';
import '../domain/scan_code.dart';
import '../domain/scan_debounce.dart';
import '../domain/scan_formats.dart';
import 'startup_channel.dart';

/// Stopwatch started at the very top of `main()`; overridden in [ProviderScope].
final Provider<Stopwatch> appStartStopwatchProvider = Provider<Stopwatch>((
  Ref ref,
) {
  throw StateError('appStartStopwatchProvider must be overridden in main()');
});

/// Single scanner controller for the whole app.
///
/// * `formats` is the fixed MyTaste set: EAN-13/8, UPC-A/E, DataMatrix, QR.
/// * ML Kit bundled model is the mobile_scanner default on Android (we do not
///   set `dev.steenbakker.mobile_scanner.useUnbundled`), so the scanner works
///   without Google Play Services and without network.
/// * `autoStart: true` means the camera starts as soon as the scanner widget is
///   mounted — for MyTaste that is the first frame after launch (warm camera).
final Provider<MobileScannerController> scannerControllerProvider =
    Provider<MobileScannerController>((Ref ref) {
      final MobileScannerController controller = MobileScannerController(
        autoStart: true,
        formats: kScanFormats,
        detectionSpeed: DetectionSpeed.normal,
        detectionTimeoutMs: 250,
        facing: CameraFacing.back,
      );
      ref.onDispose(() => unawaited(controller.dispose()));
      return controller;
    });

enum CameraWarmupPhase { starting, ready, failed }

/// Startup and first-decode timings of the scanner, in milliseconds.
@immutable
class CameraMetrics {
  const CameraMetrics({
    this.phase = CameraWarmupPhase.starting,
    this.dartWarmupMs,
    this.processWarmupMs,
    this.cameraToFirstDecodeMs,
    this.processToFirstDecodeMs,
    this.firstCode,
    this.firstFormat,
  });

  final CameraWarmupPhase phase;

  /// `main()` → camera running (Dart stopwatch).
  final int? dartWarmupMs;

  /// Android process start → camera running (native `Process.getStartElapsedRealtime`).
  final int? processWarmupMs;

  /// Camera running → first camera decode.
  final int? cameraToFirstDecodeMs;

  /// Process start → first camera decode.
  final int? processToFirstDecodeMs;

  final String? firstCode;
  final BarcodeFormat? firstFormat;

  bool get hasFirstDecode => firstCode != null;

  /// Best available "app → camera ready" number.
  int? get warmupMs => processWarmupMs ?? dartWarmupMs;

  CameraMetrics copyWith({
    CameraWarmupPhase? phase,
    int? dartWarmupMs,
    int? processWarmupMs,
    int? cameraToFirstDecodeMs,
    int? processToFirstDecodeMs,
    String? firstCode,
    BarcodeFormat? firstFormat,
  }) {
    return CameraMetrics(
      phase: phase ?? this.phase,
      dartWarmupMs: dartWarmupMs ?? this.dartWarmupMs,
      processWarmupMs: processWarmupMs ?? this.processWarmupMs,
      cameraToFirstDecodeMs:
          cameraToFirstDecodeMs ?? this.cameraToFirstDecodeMs,
      processToFirstDecodeMs:
          processToFirstDecodeMs ?? this.processToFirstDecodeMs,
      firstCode: firstCode ?? this.firstCode,
      firstFormat: firstFormat ?? this.firstFormat,
    );
  }
}

/// Watches the [scannerControllerProvider] lifecycle from app start and records
/// when the camera becomes ready and when the first decode arrives.
final NotifierProvider<CameraMetricsNotifier, CameraMetrics>
cameraMetricsProvider =
    NotifierProvider<CameraMetricsNotifier, CameraMetrics>(
      CameraMetricsNotifier.new,
    );

class CameraMetricsNotifier extends Notifier<CameraMetrics> {
  late final MobileScannerController _controller;
  bool _readyRecorded = false;
  int? _readyAtDartMs;

  @override
  CameraMetrics build() {
    _controller = ref.watch(scannerControllerProvider);
    _controller.addListener(_onControllerChanged);
    ref.onDispose(() => _controller.removeListener(_onControllerChanged));
    return const CameraMetrics();
  }

  void _onControllerChanged() {
    final MobileScannerState value = _controller.value;
    if (!_readyRecorded && value.isRunning) {
      _readyRecorded = true;
      final int dartMs = ref.read(appStartStopwatchProvider).elapsedMilliseconds;
      _readyAtDartMs = dartMs;
      state = CameraMetrics(
        phase: CameraWarmupPhase.ready,
        dartWarmupMs: dartMs,
      );
      unawaited(_readNativeWarmup());
    } else if (!_readyRecorded && value.error != null && !value.isStarting) {
      // Not latched: a retry after a denied permission can still succeed and
      // then be recorded as ready.
      state = const CameraMetrics(phase: CameraWarmupPhase.failed);
    }
  }

  Future<void> _readNativeWarmup() async {
    final int? nativeMs = await readProcessWarmupMs();
    if (!ref.mounted || nativeMs == null) {
      return;
    }
    final int? cameraToFirst = state.cameraToFirstDecodeMs;
    state = state.copyWith(
      processWarmupMs: nativeMs,
      processToFirstDecodeMs: cameraToFirst == null
          ? null
          : nativeMs + cameraToFirst,
    );
  }

  /// Records the first camera decode of the session. Later calls are ignored.
  void recordCameraDecode(ScannedCode code, int dartElapsedMs) {
    if (state.phase != CameraWarmupPhase.ready || state.hasFirstDecode) {
      return;
    }
    final int? readyAt = _readyAtDartMs;
    if (readyAt == null) {
      return;
    }
    final int cameraToFirst = math.max(0, dartElapsedMs - readyAt);
    final int base = state.processWarmupMs ?? state.dartWarmupMs ?? readyAt;
    state = state.copyWith(
      cameraToFirstDecodeMs: cameraToFirst,
      processToFirstDecodeMs: base + cameraToFirst,
      firstCode: code.value,
      firstFormat: code.format,
    );
  }
}

/// What the "last scan" card shows in the spike.
@immutable
class ScanSessionState {
  const ScanSessionState({
    this.lastCode,
    this.acceptedCount = 0,
    this.suppressedCount = 0,
  });

  final ScannedCode? lastCode;

  /// Camera decodes accepted as new cards plus manual entries.
  final int acceptedCount;

  /// Camera decodes collapsed by the 2-second duplicate window.
  final int suppressedCount;
}

final NotifierProvider<ScanSessionNotifier, ScanSessionState>
scanSessionProvider = NotifierProvider<ScanSessionNotifier, ScanSessionState>(
  ScanSessionNotifier.new,
);

class ScanSessionNotifier extends Notifier<ScanSessionState> {
  final ScanDebouncer _debouncer = ScanDebouncer();

  @override
  ScanSessionState build() {
    _debouncer.reset();
    return const ScanSessionState();
  }

  /// Feeds a code into the session. Returns `true` if it became a new card.
  bool submit(ScannedCode code) {
    final bool accepted = _debouncer.accept(code);
    if (!accepted) {
      state = ScanSessionState(
        lastCode: state.lastCode,
        acceptedCount: state.acceptedCount,
        suppressedCount: _debouncer.suppressedCount,
      );
      return false;
    }
    state = ScanSessionState(
      lastCode: code,
      acceptedCount: state.acceptedCount + 1,
      suppressedCount: _debouncer.suppressedCount,
    );
    return true;
  }

  void reset() {
    _debouncer.reset();
    state = const ScanSessionState();
  }
}

final NotifierProvider<BasketNotifier, BasketState> basketProvider =
    NotifierProvider<BasketNotifier, BasketState>(BasketNotifier.new);

class BasketNotifier extends Notifier<BasketState> {
  @override
  BasketState build() => const BasketState();

  void startAim() => state = state.startAim(DateTime.now());

  void recordCameraDecode(ScannedCode code) =>
      state = state.recordBarcode(code, DateTime.now());

  void recordMiss() => state = state.recordMiss();

  void finish() => state = state.finish();

  void reset() => state = const BasketState();
}
