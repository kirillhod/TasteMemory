// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'MyTaste';

  @override
  String get scannerTitle => 'Scanner';

  @override
  String get spikeBadge => 'Spike · Phase 0';

  @override
  String get cameraStarting => 'Starting camera…';

  @override
  String cameraReadyIn(int ms) {
    return 'App → camera: $ms ms';
  }

  @override
  String get cameraErrorTitle => 'Camera unavailable';

  @override
  String get cameraPermissionDenied =>
      'No camera access. Allow the camera in settings or enter the code manually.';

  @override
  String cameraErrorGeneric(String message) {
    return 'Could not start the camera: $message';
  }

  @override
  String get retry => 'Retry';

  @override
  String get enterCode => 'Enter code';

  @override
  String get scanHint => 'Point the camera at a barcode';

  @override
  String get tapToFocusHint => 'Tap the frame to focus';

  @override
  String get lastScanTitle => 'Last scan';

  @override
  String acceptedScans(int count) {
    return 'Scans accepted: $count';
  }

  @override
  String duplicatesSuppressed(int count) {
    return 'Duplicates suppressed: $count';
  }

  @override
  String get formatManual => 'Manual entry';

  @override
  String get firstDecodePending => 'First decode: waiting…';

  @override
  String cameraToFirstDecode(int ms) {
    return 'Camera → first decode: $ms ms';
  }

  @override
  String processToFirstDecode(int ms) {
    return 'App start → first decode: $ms ms';
  }

  @override
  String get torchOn => 'Flashlight';

  @override
  String get torchOff => 'Turn off flashlight';

  @override
  String zoomPercent(int percent) {
    return 'Zoom: $percent%';
  }

  @override
  String get manualEntryTitle => 'Enter code manually';

  @override
  String get manualEntryHint => '8–14 barcode digits';

  @override
  String get manualEntryFormatError => 'Enter 8, 12, 13 or 14 digits';

  @override
  String get manualEntryChecksumError => 'Invalid check digit';

  @override
  String manualEntryValid(String gtin) {
    return 'Check digit is valid · GTIN-14: $gtin';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get apply => 'Apply';

  @override
  String get benchmarkOpen => 'Basket benchmark';

  @override
  String benchmarkTitle(int target) {
    return 'Basket benchmark · $target items';
  }

  @override
  String benchmarkProgress(int done, int target) {
    return 'Scored $done of $target';
  }

  @override
  String get benchmarkHintIdle =>
      'Point the camera at the product barcode, then tap “Start item” and keep the phone still.';

  @override
  String benchmarkStartPosition(int position) {
    return 'Start item $position';
  }

  @override
  String benchmarkAiming(int position) {
    return 'Item $position in progress…';
  }

  @override
  String benchmarkAimElapsed(int ms) {
    return 'Elapsed: $ms ms';
  }

  @override
  String benchmarkHit(int position, int ms) {
    return '✓ Item $position: decoded in $ms ms';
  }

  @override
  String benchmarkMiss(int position) {
    return '✗ Item $position: not recognised';
  }

  @override
  String get benchmarkHintAiming =>
      'Keep the phone still — looking for a code.';

  @override
  String get benchmarkNotRecognized => 'Not recognised';

  @override
  String benchmarkMissedPositions(String positions) {
    return 'Items not recognised: $positions';
  }

  @override
  String get benchmarkFinish => 'Finish';

  @override
  String get benchmarkReset => 'Reset';

  @override
  String get benchmarkNewRun => 'New run';

  @override
  String get benchmarkSummaryTitle => 'Benchmark summary';

  @override
  String benchmarkSummaryHitRate(int hits, int total, String percent) {
    return 'Recognised on first aim: $hits of $total ($percent)';
  }

  @override
  String benchmarkSummaryLatency(
    int mean,
    int median,
    int p90,
    int min,
    int max,
  ) {
    return 'Time to decode, ms: mean $mean, median $median, p90 $p90, min $min, max $max';
  }

  @override
  String get benchmarkSummaryNoHits =>
      'No successful scans — latency statistics are unavailable.';

  @override
  String get benchmarkSummaryEmpty => 'No items scored yet.';

  @override
  String get benchmarkCopyReport => 'Copy report';

  @override
  String get benchmarkReportCopied => 'Report copied to clipboard';

  @override
  String get benchmarkReportHeader => 'MyTaste · basket benchmark';

  @override
  String benchmarkReportHitLine(
    int position,
    int ms,
    String format,
    String code,
  ) {
    return '$position. ✓ $ms ms · $format · $code';
  }

  @override
  String benchmarkReportMissLine(int position) {
    return '$position. ✗ not recognised';
  }
}
