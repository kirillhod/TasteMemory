import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/scanner_frame.dart';
import '../scanner_colors.dart';

/// Find-the-code frame drawn over the camera preview.
///
/// Decoding uses the same frame geometry plus a small margin as the
/// `MobileScanner.scanWindow` (see docs/DECISIONS.md, ADR-005/052).
class ScannerOverlay extends StatelessWidget {
  const ScannerOverlay({super.key, this.hint, this.subHint, this.accent = ScannerColors.accent});

  final String? hint;
  final String? subHint;

  /// Bracket colour; follows the user's chosen app accent (dark theme).
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Rect window = scannerOverlayWindow(constraints.biggest);
        final TextTheme textTheme = Theme.of(context).textTheme;
        final AppLocalizations l10n = AppLocalizations.of(context);

        return Stack(
          children: <Widget>[
            Positioned.fill(
              child: Semantics(
                label: l10n.scanOverlayLabel,
                child: ExcludeSemantics(
                  child: CustomPaint(
                    painter: _ScannerFramePainter(
                      window: window,
                      accent: accent,
                    ),
                  ),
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
                      style: textTheme.titleSmall?.copyWith(
                        color: ScannerColors.onSurface,
                        fontWeight: FontWeight.w600,
                        shadows: const <Shadow>[
                          Shadow(blurRadius: 8, color: ScannerColors.hintShadow),
                        ],
                      ),
                    ),
                    if (subHint != null) ...<Widget>[
                      const SizedBox(height: 4),
                      Text(
                        subHint!,
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall?.copyWith(
                          color: ScannerColors.muted,
                          shadows: const <Shadow>[
                            Shadow(blurRadius: 8, color: ScannerColors.hintShadow),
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
      const Radius.circular(AppRadii.lg),
    );

    // Dim everything outside the window.
    final Path dimPath = Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      Path()..addRRect(rrect),
    );
    canvas.drawPath(dimPath, Paint()..color = ScannerColors.dim);

    // Subtle outline + bright corner brackets.
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = ScannerColors.frameOutline,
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
