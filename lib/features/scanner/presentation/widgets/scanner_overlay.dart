import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../scanner_colors.dart';

/// Find-the-code frame drawn over the camera preview.
///
/// The frame is purely visual: decoding uses the full camera frame, which is
/// more reliable for damaged or curved packages (see docs/DECISIONS.md).
class ScannerOverlay extends StatelessWidget {
  const ScannerOverlay({super.key, this.hint, this.subHint});

  final String? hint;
  final String? subHint;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final double height = constraints.maxHeight;
        final double windowWidth = math.min(width * 0.8, 320);
        final double windowHeight = math.min(windowWidth * 0.62, height * 0.4);
        final Rect window = Rect.fromCenter(
          center: Offset(width / 2, height * 0.34),
          width: windowWidth,
          height: windowHeight,
        );

        return Stack(
          children: <Widget>[
            Positioned.fill(
              child: CustomPaint(
                painter: _ScannerFramePainter(
                  window: window,
                  accent: ScannerColors.accent,
                ),
              ),
            ),
            if (hint != null)
              Positioned(
                top: window.bottom + 20,
                left: 24,
                right: 24,
                child: Column(
                  children: <Widget>[
                    Text(
                      hint!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        shadows: <Shadow>[
                          Shadow(blurRadius: 8, color: Colors.black87),
                        ],
                      ),
                    ),
                    if (subHint != null) ...<Widget>[
                      const SizedBox(height: 4),
                      Text(
                        subHint!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          shadows: <Shadow>[
                            Shadow(blurRadius: 8, color: Colors.black87),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ScannerFramePainter extends CustomPainter {
  _ScannerFramePainter({required this.window, required this.accent});

  final Rect window;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect rrect = RRect.fromRectAndRadius(
      window,
      const Radius.circular(20),
    );

    // Dim everything outside the window.
    final Path dimPath = Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      Path()..addRRect(rrect),
    );
    canvas.drawPath(dimPath, Paint()..color = Colors.black.withValues(alpha: 0.45));

    // Subtle outline + bright corner brackets.
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white.withValues(alpha: 0.35),
    );

    final Paint bracket = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..color = accent;

    const double inset = 2;
    const double arm = 26;
    final Rect r = window.deflate(-inset);

    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(r.left, r.top + arm)
        ..lineTo(r.left, r.top)
        ..lineTo(r.left + arm, r.top),
      bracket,
    );
    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(r.right - arm, r.top)
        ..lineTo(r.right, r.top)
        ..lineTo(r.right, r.top + arm),
      bracket,
    );
    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(r.left, r.bottom - arm)
        ..lineTo(r.left, r.bottom)
        ..lineTo(r.left + arm, r.bottom),
      bracket,
    );
    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(r.right - arm, r.bottom)
        ..lineTo(r.right, r.bottom)
        ..lineTo(r.right, r.bottom - arm),
      bracket,
    );
  }

  @override
  bool shouldRepaint(covariant _ScannerFramePainter oldDelegate) {
    return oldDelegate.window != window || oldDelegate.accent != accent;
  }
}
