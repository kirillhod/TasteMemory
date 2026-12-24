import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/scanner_providers.dart';
import '../domain/scan_code.dart';
import '../domain/scan_formats.dart';
import 'scanner_colors.dart';
import 'widgets/benchmark_panel.dart';
import 'widgets/manual_code_dialog.dart';
import 'widgets/scan_status_panel.dart';
import 'widgets/scanner_overlay.dart';

/// Phase 0 benchmark spike: the single screen of the app.
///
/// It is the S2 scanner in its minimal form (full-screen preview, fixed formats,
/// torch, tap-to-focus, zoom, duplicate debounce, manual code entry) plus the
/// instrumentation needed for the benchmark gate (startup timing, first decode
/// timing, 50-item basket run).
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  bool _benchmarkOpen = false;

  void _onDetect(BarcodeCapture capture) {
    final DateTime now = DateTime.now();
    final ScannedCode? code = pickScannedCode(capture.barcodes, now);
    if (code == null) {
      return;
    }

    final int elapsedMs = ref
        .read(appStartStopwatchProvider)
        .elapsedMilliseconds;
    ref.read(cameraMetricsProvider.notifier).recordCameraDecode(code, elapsedMs);
    ref.read(scanSessionProvider.notifier).submit(code);

    // The benchmark has its own latch per position: a code repeated within two
    // seconds still counts as a hit for the next basket position, so the
    // session debounce above never gates the benchmark.
    if (ref.read(basketProvider).isAiming) {
      ref.read(basketProvider.notifier).recordCameraDecode(code);
    }
  }

  Future<void> _enterCodeManually() async {
    final String? gtin14 = await showManualCodeDialog(context);
    if (gtin14 == null || !mounted) {
      return;
    }
    ref
        .read(scanSessionProvider.notifier)
        .submit(
          ScannedCode.manual(value: gtin14, capturedAt: DateTime.now()),
        );
  }

  Future<void> _retryCamera(MobileScannerController controller) async {
    try {
      await controller.start();
    } on Object {
      // The failure is rendered from controller.value.error via errorBuilder.
    }
  }

  Future<void> _toggleTorch(MobileScannerController controller) async {
    try {
      await controller.toggleTorch();
    } on Object {
      // No flash unit or camera not ready: keep the UI alive, state is unchanged.
    }
  }

  Future<void> _setZoom(
    MobileScannerController controller,
    double value,
  ) async {
    if (!controller.value.isRunning) {
      return;
    }
    try {
      await controller.setZoomScale(value);
    } on Object {
      // Camera stopped between the check and the call: ignore.
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MobileScannerController controller = ref.watch(
      scannerControllerProvider,
    );
    final CameraMetrics metrics = ref.watch(cameraMetricsProvider);
    final ScanSessionState session = ref.watch(scanSessionProvider);

    return Theme(
      data: AppTheme.dark(),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            MobileScanner(
              controller: controller,
              onDetect: _onDetect,
              fit: BoxFit.cover,
              tapToFocus: true,
              placeholderBuilder: (BuildContext context) =>
                  const ColoredBox(color: Colors.black),
              errorBuilder:
                  (BuildContext context, MobileScannerException error) =>
                      _CameraErrorView(
                        error: error,
                        onRetry: () => unawaited(_retryCamera(controller)),
                        onEnterCode: () => unawaited(_enterCodeManually()),
                      ),
              overlayBuilder:
                  (BuildContext context, BoxConstraints constraints) =>
                      IgnorePointer(
                        child: ScannerOverlay(
                          hint: _benchmarkOpen ? null : l10n.scanHint,
                          subHint: _benchmarkOpen
                              ? null
                              : l10n.tapToFocusHint,
                        ),
                      ),
            ),
            ValueListenableBuilder<MobileScannerState>(
              valueListenable: controller,
              builder:
                  (
                    BuildContext context,
                    MobileScannerState camera,
                    Widget? _,
                  ) {
                    final bool cameraFailed =
                        camera.error != null && !camera.isRunning;
                    final bool showStarting =
                        !camera.isRunning &&
                        camera.error == null &&
                        metrics.phase == CameraWarmupPhase.starting;
                    final double maxPanelHeight =
                        MediaQuery.sizeOf(context).height * 0.72;

                    return SafeArea(
                      child: Stack(
                        children: <Widget>[
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            child: _TopBar(metrics: metrics),
                          ),
                          if (showStarting)
                            Positioned.fill(
                              child: Center(
                                child: _StartingIndicator(
                                  label: l10n.cameraStarting,
                                ),
                              ),
                            ),
                          if (!cameraFailed)
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: _BottomGradient(
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxHeight: maxPanelHeight,
                                  ),
                                  child: SingleChildScrollView(
                                    child: _benchmarkOpen
                                        ? BenchmarkPanel(
                                            onClose: () => setState(
                                              () => _benchmarkOpen = false,
                                            ),
                                          )
                                        : ScanStatusPanel(
                                            session: session,
                                            metrics: metrics,
                                            torchOn:
                                                camera.torchState ==
                                                TorchState.on,
                                            zoomScale: camera.zoomScale,
                                            onToggleTorch: () => unawaited(
                                              _toggleTorch(controller),
                                            ),
                                            onZoomChanged: (double value) =>
                                                unawaited(
                                                  _setZoom(controller, value),
                                                ),
                                            onEnterCode: () => unawaited(
                                              _enterCodeManually(),
                                            ),
                                            onOpenBenchmark: () => setState(
                                              () => _benchmarkOpen = true,
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.metrics});

  final CameraMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xCC000000), Colors.transparent],
        ),
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.restaurant_menu,
            color: ScannerColors.accent,
            size: 22,
          ),
          const SizedBox(width: 8),
          Text(
            l10n.appTitle,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: _StatusChip(metrics: metrics),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.metrics});

  final CameraMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    final Widget content = switch (metrics.phase) {
      CameraWarmupPhase.starting => Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const SizedBox(
            width: 12,
            height: 12,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white70,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            l10n.cameraStarting,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
      CameraWarmupPhase.ready => Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.check_circle,
            color: ScannerColors.success,
            size: 15,
          ),
          const SizedBox(width: 6),
          Text(
            l10n.cameraReadyIn(metrics.warmupMs ?? 0),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      CameraWarmupPhase.failed => Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.error_outline,
            color: ScannerColors.danger,
            size: 15,
          ),
          const SizedBox(width: 6),
          Text(
            l10n.cameraErrorTitle,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: content,
    );
  }
}

class _StartingIndicator extends StatelessWidget {
  const _StartingIndicator({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: ScannerColors.accent,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _CameraErrorView extends StatelessWidget {
  const _CameraErrorView({
    required this.error,
    required this.onRetry,
    required this.onEnterCode,
  });

  final MobileScannerException error;
  final VoidCallback onRetry;
  final VoidCallback onEnterCode;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool denied =
        error.errorCode == MobileScannerErrorCode.permissionDenied;
    final String message = denied
        ? l10n.cameraPermissionDenied
        : l10n.cameraErrorGeneric(
            error.errorDetails?.message ?? error.errorCode.name,
          );

    return ColoredBox(
      color: Colors.black,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(
                  Icons.no_photography_outlined,
                  color: Colors.white54,
                  size: 56,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.cameraErrorTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: <Widget>[
                    FilledButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh),
                      label: Text(l10n.retry),
                    ),
                    OutlinedButton.icon(
                      onPressed: onEnterCode,
                      icon: const Icon(Icons.keyboard),
                      label: Text(l10n.enterCode),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomGradient extends StatelessWidget {
  const _BottomGradient({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Colors.transparent,
            Color(0xD9000000),
            Colors.black,
          ],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 36, 16, 12),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: child,
        ),
      ),
    );
  }
}
