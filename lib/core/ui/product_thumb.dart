import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';

/// Product photo with graceful fallbacks: local (compressed) photo → OFF image
/// from cache → first letter of the name.
class ProductThumb extends StatelessWidget {
  const ProductThumb({super.key, required this.product, this.size = 48});

  final Product product;
  final double size;

  @override
  Widget build(BuildContext context) {
    final String? photoPath = product.photoPath;
    final String? imageUrl = product.imageUrl;
    Widget child;
    if (photoPath != null && File(photoPath).existsSync()) {
      child = Image.file(
        File(photoPath),
        fit: BoxFit.cover,
        errorBuilder: (BuildContext _, Object _, StackTrace? _) => _letter(context),
      );
    } else if (imageUrl != null && imageUrl.startsWith('http')) {
      child = CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        placeholder: (BuildContext _, String _) => _letter(context),
        errorWidget: (BuildContext _, String _, Object _) => _letter(context),
      );
    } else {
      child = _letter(context);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.24),
      child: SizedBox(width: size, height: size, child: child),
    );
  }

  Widget _letter(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String name = product.name.trim();
    final String letter = name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();
    return ColoredBox(
      color: scheme.primaryContainer,
      child: Center(
        child: Text(
          letter,
          style: TextStyle(
            color: scheme.onPrimaryContainer,
            fontWeight: FontWeight.w700,
            fontSize: size * 0.42,
          ),
        ),
      ),
    );
  }
}
