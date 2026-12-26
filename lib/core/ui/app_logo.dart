import 'package:material_ui/material_ui.dart';

/// Drop-in brand accent: the full-bleed square logo from
/// `assets/branding/logo.png`, rounded like product thumbs so it reads as the
/// app icon on onboarding and About screens.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.24),
      child: Image.asset(
        'assets/branding/logo.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        semanticLabel: 'TasteMemory',
      ),
    );
  }
}
