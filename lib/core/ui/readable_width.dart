import 'package:material_ui/material_ui.dart';

/// Keeps primary content readable on wide screens while staying full-width on
/// phones (no extra dependency, works with the existing Material layout).
class ReadableWidth extends StatelessWidget {
  const ReadableWidth({super.key, this.maxWidth = 720, required this.child});

  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}
