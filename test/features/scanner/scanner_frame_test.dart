import 'dart:ui';

import 'package:flutter/services.dart' show DeviceOrientation;
import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/features/scanner/domain/scanner_frame.dart';

void main() {
  group('scanner window geometry', () {
    test('visible frame keeps the established position and size', () {
      const Size size = Size(360, 720);
      final Rect window = scannerOverlayWindow(size);
      expect(window.width, closeTo(288, 0.001));
      expect(window.height, closeTo(288 * 0.62, 0.001));
      expect(window.center.dx, closeTo(180, 0.001));
      expect(window.center.dy, closeTo(720 * 0.34, 0.001));
    });

    test('scan window wraps the visible frame with a small margin and clamps to bounds', () {
      const Size size = Size(360, 720);
      final Rect overlay = scannerOverlayWindow(size);
      final Rect scan = scannerScanWindow(size);
      expect(scan.left, closeTo(overlay.left - kScanWindowMargin, 0.001));
      expect(scan.top, closeTo(overlay.top - kScanWindowMargin, 0.001));
      expect(scan.right, closeTo(overlay.right + kScanWindowMargin, 0.001));
      expect(scan.bottom, closeTo(overlay.bottom + kScanWindowMargin, 0.001));
      expect(scan.left, greaterThanOrEqualTo(0));
      expect(scan.top, greaterThanOrEqualTo(0));
      expect(scan.right, lessThanOrEqualTo(size.width));
      expect(scan.bottom, lessThanOrEqualTo(size.height));
    });

    test('scan window stays inside the widget at wide/landscape sizes', () {
      const Size size = Size(800, 400);
      final Rect scan = scannerScanWindow(size);
      expect(scan.left, greaterThanOrEqualTo(0));
      expect(scan.top, greaterThanOrEqualTo(0));
      expect(scan.right, lessThanOrEqualTo(size.width));
      expect(scan.bottom, lessThanOrEqualTo(size.height));
    });
  });

  group('tap-to-focus mapping', () {
    test('center of a cover-cropped preview maps to camera center', () {
      final Offset point = focusPointForTap(
        localPosition: const Offset(180, 360),
        widgetSize: const Size(360, 720),
        textureSize: const Size(720, 960),
        orientation: DeviceOrientation.portraitUp,
      );
      expect(point.dx, closeTo(0.5, 0.001));
      expect(point.dy, closeTo(0.5, 0.001));
    });

    test('accounts for horizontal cover crop', () {
      // Texture 300x400 in a 300x600 widget: cover scales by 1.5, drawn width 450,
      // cropped by 75 px on each side.
      Offset map(Offset tap) => focusPointForTap(
        localPosition: tap,
        widgetSize: const Size(300, 600),
        textureSize: const Size(300, 400),
        orientation: DeviceOrientation.portraitUp,
      );
      expect(map(const Offset(0, 0)).dx, closeTo(75 / 1.5 / 300, 0.001));
      expect(map(const Offset(0, 0)).dy, closeTo(0, 0.001));
      expect(map(const Offset(300, 600)).dx, closeTo(1 - 75 / 1.5 / 300, 0.001));
      expect(map(const Offset(300, 600)).dy, closeTo(1, 0.001));
      expect(map(const Offset(150, 300)).dx, closeTo(0.5, 0.001));
    });

    test('handles landscape orientation and clamps to 0..1', () {
      final Offset point = focusPointForTap(
        localPosition: const Offset(-500, 900),
        widgetSize: const Size(300, 600),
        textureSize: const Size(400, 300),
        orientation: DeviceOrientation.landscapeLeft,
      );
      expect(point.dx, 0);
      expect(point.dy, 1);
    });

    test('falls back to widget-relative coordinates without a texture size', () {
      final Offset point = focusPointForTap(
        localPosition: const Offset(50, 100),
        widgetSize: const Size(200, 400),
        textureSize: Size.zero,
        orientation: DeviceOrientation.portraitUp,
      );
      expect(point.dx, closeTo(0.25, 0.001));
      expect(point.dy, closeTo(0.25, 0.001));
    });
  });
}
