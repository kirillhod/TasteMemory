import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../domain/scan_code.dart';
import '../domain/scan_formats.dart';

/// What the Scan tab is looking for: a product code (default) or a group
/// invite QR (entered via "Join by QR").
enum ScannerPurpose { product, invite }

final NotifierProvider<ScannerPurposeNotifier, ScannerPurpose> scannerPurposeProvider =
    NotifierProvider<ScannerPurposeNotifier, ScannerPurpose>(
      ScannerPurposeNotifier.new,
    );

class ScannerPurposeNotifier extends Notifier<ScannerPurpose> {
  @override
  ScannerPurpose build() => ScannerPurpose.product;

  void set(ScannerPurpose purpose) => state = purpose;

  void reset() => state = ScannerPurpose.product;
}

/// Decodes codes from a local image file (gallery screenshot).
abstract class ImageCodeDecoder {
  Future<List<ScannedCode>> decodeImage(String path);
}

class MobileScannerImageDecoder implements ImageCodeDecoder {
  const MobileScannerImageDecoder(this._controller);

  final MobileScannerController _controller;

  @override
  Future<List<ScannedCode>> decodeImage(String path) async {
    final BarcodeCapture? capture = await _controller.analyzeImage(
      path,
      formats: kScanFormats,
    );
    final List<Barcode> barcodes = capture?.barcodes ?? const <Barcode>[];
    return scannedCodesFromBarcodes(barcodes, DateTime.now());
  }
}

final Provider<ImageCodeDecoder> imageCodeDecoderProvider = Provider<ImageCodeDecoder>(
  (Ref ref) => MobileScannerImageDecoder(ref.watch(scannerControllerProvider)),
);

/// Single scanner controller for the whole app (S2).
///
/// * `formats` is the fixed TasteMemory set: EAN-13/8, UPC-A/E, DataMatrix, QR.
/// * ML Kit bundled model is the mobile_scanner default on Android (no
///   `useUnbundled`), so scanning works without Google Play Services / network.
/// * `autoStart: false`: mounting the scanner widget does not turn the camera
///   on. `ScannerTab` wakes it when the scan tab becomes active and releases it
///   after the post-leave grace period (ADR-027).
///
/// Known limitation (ADR-078, evaluated 2026-12-28): inverted 2D codes (white
/// on black) are not read by ML Kit by default. `invertImage: true` is
/// deliberately NOT enabled: it converts every frame to a Bitmap and would
/// flip normal dark-on-light codes unless a dual-pass is built.
final Provider<MobileScannerController> scannerControllerProvider =
    Provider<MobileScannerController>((Ref ref) {
      final MobileScannerController controller = MobileScannerController(
        autoStart: false,
        formats: kScanFormats,
        detectionSpeed: DetectionSpeed.normal,
        detectionTimeoutMs: 250,
        facing: CameraFacing.back,
      );
      ref.onDispose(() => unawaited(controller.dispose()));
      return controller;
    });
