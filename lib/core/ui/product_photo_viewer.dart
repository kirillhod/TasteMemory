import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';

/// Whether the product has a displayable photo (local file or OFF image URL).
bool productHasPhoto(Product product) {
  final String? path = product.photoPath;
  if (path != null && path.isNotEmpty && File(path).existsSync()) {
    return true;
  }
  return product.imageUrl?.startsWith('http') ?? false;
}

/// Opens the product photo full-screen with pinch-zoom.
Future<void> showProductPhotoViewer(BuildContext context, Product product) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (BuildContext _) => ProductPhotoViewer(product: product),
    ),
  );
}

class ProductPhotoViewer extends StatelessWidget {
  const ProductPhotoViewer({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          product.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SizedBox.expand(
        child: InteractiveViewer(
          minScale: 1,
          maxScale: 6,
          child: Center(child: _image()),
        ),
      ),
    );
  }

  Widget _image() {
    final String? path = product.photoPath;
    if (path != null && path.isNotEmpty && File(path).existsSync()) {
      return Image.file(
        File(path),
        fit: BoxFit.contain,
        errorBuilder: (BuildContext _, Object _, StackTrace? _) => _fallback(),
      );
    }
    final String? url = product.imageUrl;
    if (url != null && url.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.contain,
        placeholder: (BuildContext _, String _) =>
            const CircularProgressIndicator(color: Colors.white),
        errorWidget: (BuildContext _, String _, Object _) => _fallback(),
      );
    }
    return _fallback();
  }

  Widget _fallback() {
    return const Padding(
      padding: EdgeInsets.all(32),
      child: Icon(Icons.image_not_supported_outlined, color: Colors.white54, size: 64),
    );
  }
}
