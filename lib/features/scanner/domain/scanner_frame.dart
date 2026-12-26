import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart' show DeviceOrientation;

/// Extra logical pixels around the drawn frame that still count as "inside"
/// the scanner window. Keeps wide 1D barcodes scannable without letting codes
/// far outside the frame trigger.
const double kScanWindowMargin = 10;

/// The visible find-the-code frame, in scanner widget coordinates.
Rect scannerOverlayWindow(Size size) {
  if (size.isEmpty) {
    return Rect.zero;
  }
  final double windowWidth = math.min(size.width * 0.8, 320);
  final double windowHeight = math.min(windowWidth * 0.62, size.height * 0.4);
  return Rect.fromCenter(
    center: Offset(size.width / 2, size.height * 0.34),
    width: windowWidth,
    height: windowHeight,
  );
}

/// Decoding region for `MobileScanner.scanWindow`: the visible frame plus a
/// small margin, clamped to the scanner widget bounds.
Rect scannerScanWindow(Size size) {
  if (size.isEmpty) {
    return Rect.zero;
  }
  final Rect inflated = scannerOverlayWindow(size).inflate(kScanWindowMargin);
  return Rect.fromLTRB(
    inflated.left.clamp(0.0, size.width),
    inflated.top.clamp(0.0, size.height),
    inflated.right.clamp(0.0, size.width),
    inflated.bottom.clamp(0.0, size.height),
  );
}

/// Maps a tap in scanner widget coordinates to the normalized (0..1) camera
/// preview coordinates accepted by `MobileScannerController.setFocusPoint`.
///
/// The preview is drawn with [BoxFit.cover], so the texture may be scaled up
/// and cropped horizontally or vertically; the orientation handling mirrors
/// `ScanWindowUtils` in `mobile_scanner`.
Offset focusPointForTap({
  required Offset localPosition,
  required Size widgetSize,
  required Size textureSize,
  required DeviceOrientation orientation,
}) {
  if (widgetSize.isEmpty) {
    return Offset.zero;
  }
  if (textureSize.isEmpty) {
    return Offset(
      (localPosition.dx / widgetSize.width).clamp(0.0, 1.0),
      (localPosition.dy / widgetSize.height).clamp(0.0, 1.0),
    );
  }
  final Size texture =
      orientation == DeviceOrientation.landscapeLeft ||
          orientation == DeviceOrientation.landscapeRight
      ? textureSize.flipped
      : textureSize;
  final double scale = math.max(
    widgetSize.width / texture.width,
    widgetSize.height / texture.height,
  );
  final double drawnWidth = texture.width * scale;
  final double drawnHeight = texture.height * scale;
  final double left = (widgetSize.width - drawnWidth) / 2;
  final double top = (widgetSize.height - drawnHeight) / 2;
  final double nx = ((localPosition.dx - left) / scale) / texture.width;
  final double ny = ((localPosition.dy - top) / scale) / texture.height;
  return Offset(nx.clamp(0.0, 1.0), ny.clamp(0.0, 1.0));
}
