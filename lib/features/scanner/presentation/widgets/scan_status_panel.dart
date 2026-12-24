import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../application/scanner_providers.dart';
import '../../domain/scan_code.dart';
import '../../domain/scan_formats.dart';
import '../scanner_colors.dart';

/// Bottom panel of the scanner in normal (non-benchmark) mode:
/// last scan card, first-decode timings, torch / zoom controls and the two
/// actions (manual code entry, basket benchmark).
class ScanStatusPanel extends StatelessWidget {
  const ScanStatusPanel({
    super.key,
    required this.session,
    required this.metrics,
    required this.torchOn,
    required this.zoomScale,
    required this.onToggleTorch,
    required this.onZoomChanged,
    required this.onEnterCode,
    required this.onOpenBenchmark,
  });

  final ScanSessionState session;
  final CameraMetrics metrics;
  final bool torchOn;
  final double zoomScale;
  final VoidCallback onToggleTorch;
  final ValueChanged<double> onZoomChanged;
  final VoidCallback onEnterCode;
  final VoidCallback onOpenBenchmark;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScannedCode? lastCode = session.lastCode;
    final double zoom = zoomScale.clamp(0.0, 1.0);
    const ButtonStyle compactButtonStyle = ButtonStyle(
      padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
        EdgeInsets.symmetric(horizontal: 12),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (lastCode != null) ...<Widget>[
          _LastScanCard(
            code: lastCode,
            acceptedCount: session.acceptedCount,
            suppressedCount: session.suppressedCount,
          ),
          const SizedBox(height: 12),
        ],
        _MetricsWrap(metrics: metrics),
        if (lastCode != null || metrics.hasFirstDecode) const SizedBox(height: 10),
        Row(
          children: <Widget>[
            IconButton.filledTonal(
              onPressed: onToggleTorch,
              tooltip: torchOn ? l10n.torchOff : l10n.torchOn,
              icon: Icon(torchOn ? Icons.flashlight_on : Icons.flashlight_off),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Slider(
                value: zoom,
                onChanged: onZoomChanged,
                activeColor: ScannerColors.accent,
                inactiveColor: Colors.white24,
              ),
            ),
            SizedBox(
              width: 84,
              child: Text(
                l10n.zoomPercent((zoom * 100).round()),
                textAlign: TextAlign.end,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onEnterCode,
                style: compactButtonStyle,
                icon: const Icon(Icons.keyboard, size: 18),
                label: Text(
                  l10n.enterCode,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: onOpenBenchmark,
                style: compactButtonStyle,
                icon: const Icon(Icons.timer_outlined, size: 18),
                label: Text(
                  l10n.benchmarkOpen,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LastScanCard extends StatelessWidget {
  const _LastScanCard({
    required this.code,
    required this.acceptedCount,
    required this.suppressedCount,
  });

  final ScannedCode code;
  final int acceptedCount;
  final int suppressedCount;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String formatLabel = code.isManual
        ? l10n.formatManual
        : scanFormatLabel(code.format!);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: ScannerColors.accent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              code.isManual ? Icons.keyboard : Icons.qr_code_2,
              color: ScannerColors.accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '${l10n.lastScanTitle} · $formatLabel',
                  style: const TextStyle(
                    color: ScannerColors.accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  code.value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 12,
                  runSpacing: 2,
                  children: <Widget>[
                    Text(
                      l10n.acceptedScans(acceptedCount),
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                    if (suppressedCount > 0)
                      Text(
                        l10n.duplicatesSuppressed(suppressedCount),
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricsWrap extends StatelessWidget {
  const _MetricsWrap({required this.metrics});

  final CameraMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    if (!metrics.hasFirstDecode) {
      return Wrap(
        children: <Widget>[
          _MetricChip(
            icon: Icons.hourglass_empty,
            text: l10n.firstDecodePending,
          ),
        ],
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: <Widget>[
        _MetricChip(
          icon: Icons.bolt,
          text: l10n.cameraToFirstDecode(metrics.cameraToFirstDecodeMs!),
        ),
        if (metrics.processToFirstDecodeMs != null)
          _MetricChip(
            icon: Icons.rocket_launch_outlined,
            text: l10n.processToFirstDecode(metrics.processToFirstDecodeMs!),
          ),
      ],
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: Colors.white70),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
