import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../domain/scan_formats.dart';

/// Single scanner controller for the whole app (S2).
///
/// * `formats` is the fixed TasteMemory set: EAN-13/8, UPC-A/E, DataMatrix, QR.
/// * ML Kit bundled model is the mobile_scanner default on Android (no
///   `useUnbundled`), so scanning works without Google Play Services / network.
/// * `autoStart: true`: the camera starts as soon as the scanner widget is
///   mounted. The shell keeps that widget mounted from launch (IndexedStack),
///   which is what makes the camera warm when the owner opens the scanner.
///
/// Known limitation (ADR-014): inverted 2D codes (white on black) are not read
/// by ML Kit by default; `invertImage: true` is the candidate fix to evaluate
/// on a live device.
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
