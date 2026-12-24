import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../application/scanner_providers.dart';
import '../../domain/basket_benchmark.dart';
import '../scanner_colors.dart';

/// Phase 0 basket benchmark UI (overlay on the live scanner preview).
///
/// Protocol (docs/BENCHMARK.md): aim at the product, tap "Start item", keep the
/// phone still. The first decode is a first-aim hit with latency = tap → decode.
/// If nothing is decoded, the tester taps "Not recognised".
class BenchmarkPanel extends ConsumerStatefulWidget {
  const BenchmarkPanel({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  ConsumerState<BenchmarkPanel> createState() => _BenchmarkPanelState();
}

class _BenchmarkPanelState extends ConsumerState<BenchmarkPanel> {
  Timer? _ticker;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  /// Repaints the live elapsed timer only while a position is being aimed.
  void _syncTicker(bool aiming) {
    if (aiming) {
      _ticker ??= Timer.periodic(const Duration(milliseconds: 100), (_) {
        if (mounted) {
          setState(() {});
        }
      });
    } else {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  String _percent(double rate) {
    return NumberFormat.decimalPercentPattern(
      locale: Localizations.localeOf(context).toLanguageTag(),
      decimalDigits: 1,
    ).format(rate);
  }

  Future<void> _copyReport(AppLocalizations l10n, BasketState basket) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String report = _buildReport(l10n, basket);
    await Clipboard.setData(ClipboardData(text: report));
    messenger.showSnackBar(SnackBar(content: Text(l10n.benchmarkReportCopied)));
  }

  String _buildReport(AppLocalizations l10n, BasketState basket) {
    final BasketSummary summary = basket.summary;
    final StringBuffer buffer = StringBuffer()
      ..writeln(l10n.benchmarkReportHeader);

    if (summary.total == 0) {
      buffer.writeln(l10n.benchmarkSummaryEmpty);
      return buffer.toString().trimRight();
    }

    buffer.writeln(
      l10n.benchmarkSummaryHitRate(
        summary.hits,
        summary.total,
        _percent(summary.hitRate),
      ),
    );
    if (summary.hasLatencyStats) {
      buffer.writeln(
        l10n.benchmarkSummaryLatency(
          summary.meanMs!,
          summary.medianMs!,
          summary.p90Ms!,
          summary.minMs!,
          summary.maxMs!,
        ),
      );
    } else {
      buffer.writeln(l10n.benchmarkSummaryNoHits);
    }
    for (final BasketResult result in basket.results) {
      if (result.hit && result.latencyMs != null) {
        buffer.writeln(
          l10n.benchmarkReportHitLine(
            result.position,
            result.latencyMs!,
            result.formatLabel ?? '—',
            result.code ?? '—',
          ),
        );
      } else {
        buffer.writeln(l10n.benchmarkReportMissLine(result.position));
      }
    }
    return buffer.toString().trimRight();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final BasketState basket = ref.watch(basketProvider);
    final BasketNotifier notifier = ref.read(basketProvider.notifier);
    _syncTicker(basket.isAiming);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            const Icon(
              Icons.timer_outlined,
              color: ScannerColors.accent,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.benchmarkTitle(basket.target),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              onPressed: widget.onClose,
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              icon: const Icon(Icons.close, color: Colors.white70),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: basket.results.length / basket.target,
            minHeight: 6,
            color: ScannerColors.accent,
            backgroundColor: Colors.white12,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.benchmarkProgress(basket.results.length, basket.target),
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 12),
        if (basket.isFinished)
          _SummaryView(
            basket: basket,
            percent: _percent(basket.summary.hitRate),
            onCopy: basket.results.isEmpty
                ? null
                : () => _copyReport(l10n, basket),
            onNewRun: notifier.reset,
          )
        else
          _buildActive(l10n, basket, notifier),
      ],
    );
  }

  Widget _buildActive(
    AppLocalizations l10n,
    BasketState basket,
    BasketNotifier notifier,
  ) {
    switch (basket.phase) {
      case BasketPhase.idle:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.benchmarkHintIdle,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: notifier.startAim,
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(l10n.benchmarkStartPosition(basket.nextPosition)),
            ),
          ],
        );

      case BasketPhase.aiming:
        final int elapsed = basket.elapsedWhileAiming(DateTime.now()) ?? 0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.benchmarkAiming(basket.nextPosition),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.benchmarkAimElapsed(elapsed),
              style: const TextStyle(
                color: ScannerColors.accent,
                fontSize: 13,
                fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.benchmarkHintAiming,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: notifier.recordMiss,
              icon: const Icon(Icons.block),
              label: Text(l10n.benchmarkNotRecognized),
            ),
          ],
        );

      case BasketPhase.hit:
      case BasketPhase.miss:
        final BasketResult? last = basket.lastResult;
        final bool hit = basket.phase == BasketPhase.hit;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (last != null)
              Text(
                hit
                    ? l10n.benchmarkHit(last.position, last.latencyMs ?? 0)
                    : l10n.benchmarkMiss(last.position),
                style: TextStyle(
                  color: hit ? ScannerColors.success : ScannerColors.danger,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: basket.canStartPosition ? notifier.startAim : null,
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(l10n.benchmarkStartPosition(basket.nextPosition)),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                TextButton(
                  onPressed: notifier.finish,
                  child: Text(l10n.benchmarkFinish),
                ),
                TextButton(
                  onPressed: notifier.reset,
                  child: Text(l10n.benchmarkReset),
                ),
              ],
            ),
          ],
        );

      case BasketPhase.finished:
        return const SizedBox.shrink();
    }
  }
}

class _SummaryView extends StatelessWidget {
  const _SummaryView({
    required this.basket,
    required this.percent,
    required this.onCopy,
    required this.onNewRun,
  });

  final BasketState basket;
  final String percent;
  final VoidCallback? onCopy;
  final VoidCallback onNewRun;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final BasketSummary summary = basket.summary;
    final List<int> missedPositions = basket.results
        .where((BasketResult r) => !r.hit)
        .map((BasketResult r) => r.position)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.benchmarkSummaryTitle,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        if (summary.total == 0)
          Text(
            l10n.benchmarkSummaryEmpty,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          )
        else ...<Widget>[
          Text(
            l10n.benchmarkSummaryHitRate(
              summary.hits,
              summary.total,
              percent,
            ),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 6),
          if (summary.hasLatencyStats)
            Text(
              l10n.benchmarkSummaryLatency(
                summary.meanMs!,
                summary.medianMs!,
                summary.p90Ms!,
                summary.minMs!,
                summary.maxMs!,
              ),
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                height: 1.35,
              ),
            )
          else
            Text(
              l10n.benchmarkSummaryNoHits,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          if (missedPositions.isNotEmpty) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              l10n.benchmarkMissedPositions(missedPositions.join(', ')),
              style: const TextStyle(
                color: ScannerColors.danger,
                fontSize: 12,
                height: 1.35,
              ),
            ),
          ],
        ],
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: onCopy,
          icon: const Icon(Icons.copy_all_outlined),
          label: Text(l10n.benchmarkCopyReport),
        ),
        const SizedBox(height: 4),
        TextButton.icon(
          onPressed: onNewRun,
          icon: const Icon(Icons.refresh),
          label: Text(l10n.benchmarkNewRun),
        ),
      ],
    );
  }
}
