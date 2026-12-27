import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/ui/confirm_dialog.dart';
import '../../core/ui/photo_pick_flow.dart';
import '../../core/ui/product_thumb.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../core/ui/app_error.dart';

/// Edits product info after creation: name, brand, photo (camera or gallery) and
/// all composition/characteristic fields. The product key (`ref`) never changes,
/// so verdicts and codes stay attached.
class ProductEditScreen extends ConsumerStatefulWidget {
  const ProductEditScreen({super.key, required this.productRef});

  final String productRef;

  @override
  ConsumerState<ProductEditScreen> createState() => _ProductEditScreenState();
}

class _ProductEditScreenState extends ConsumerState<ProductEditScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _brand = TextEditingController();
  final TextEditingController _ingredients = TextEditingController();
  final TextEditingController _allergens = TextEditingController();
  final TextEditingController _quantity = TextEditingController();
  final TextEditingController _categories = TextEditingController();
  final TextEditingController _manufacturer = TextEditingController();
  final TextEditingController _origin = TextEditingController();
  bool _seeded = false;
  String? _photoPath;
  bool _nameError = false;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _brand.dispose();
    _ingredients.dispose();
    _allergens.dispose();
    _quantity.dispose();
    _categories.dispose();
    _manufacturer.dispose();
    _origin.dispose();
    super.dispose();
  }

  void _seed(Product product) {
    if (_seeded) {
      return;
    }
    _seeded = true;
    _name.text = product.name;
    _brand.text = product.brand ?? '';
    _ingredients.text = product.ingredients ?? '';
    _allergens.text = product.allergens ?? '';
    _quantity.text = product.quantity ?? '';
    _categories.text = product.categories ?? '';
    _manufacturer.text = product.manufacturer ?? '';
    _origin.text = product.origin ?? '';
    _photoPath = product.photoPath;
  }

  Future<void> _pickPhoto() async {
    final String? path = await pickProductPhotoFlow(context, ref);
    if (path != null && mounted) {
      setState(() => _photoPath = path);
    }
  }

  Future<void> _save() async {
    if (_busy) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    if (_name.text.trim().isEmpty) {
      setState(() => _nameError = true);
      return;
    }
    setState(() {
      _nameError = false;
      _busy = true;
    });
    try {
      await ref.read(repositoryProvider).updateProduct(
        ref: widget.productRef,
        name: _name.text,
        brand: _brand.text,
        photoPath: _photoPath,
        ingredients: _ingredients.text,
        allergens: _allergens.text,
        quantity: _quantity.text,
        categories: _categories.text,
        manufacturer: _manufacturer.text,
        origin: _origin.text,
      );
      if (!mounted) {
        return;
      }
      messenger.showSnackBar(SnackBar(content: Text(l10n.productEditSaved)));
      navigator.pop();
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _busy = false);
      messenger.showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, error))));
    }
  }

  Future<void> _deleteProduct() async {
    if (_busy) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    final bool confirmed = await showConfirmDialog(
      context,
      title: l10n.productDeleteTitle,
      body: l10n.productDeleteBody,
      confirmLabel: l10n.productDeleteConfirm,
      confirmColor: Theme.of(context).colorScheme.error,
    );
    if (!confirmed || !mounted) {
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(repositoryProvider).deleteProduct(widget.productRef);
      if (!mounted) {
        return;
      }
      messenger.showSnackBar(SnackBar(content: Text(l10n.productDeleted)));
      navigator.pop(true);
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _busy = false);
      messenger.showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final List<Product> products = ref.watch(productsProvider).value ?? const <Product>[];
    Product? product;
    for (final Product candidate in products) {
      if (candidate.ref == widget.productRef) {
        product = candidate;
        break;
      }
    }
    final bool ready = ref.watch(dataReadyProvider);

    if (product == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.productEditTitle)),
        body: Center(
          child: ready ? Text(l10n.cardNotFound) : const CircularProgressIndicator(),
        ),
      );
    }

    _seed(product);
    final Product preview = product.copyWith(photoPath: _photoPath);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.productEditTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Center(child: ProductThumb(product: preview, size: 120)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.center,
            children: <Widget>[
              OutlinedButton.icon(
                onPressed: _busy ? null : _pickPhoto,
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(_photoPath == null ? l10n.manualPhotoPick : l10n.manualPhotoChange),
              ),
              if (_photoPath != null)
                TextButton.icon(
                  onPressed: _busy ? null : () => setState(() => _photoPath = null),
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.manualPhotoRemove),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.manualPhotoNote,
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.manualNameLabel,
              errorText: _nameError ? l10n.manualNameRequired : null,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() => _nameError = false),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _brand,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: l10n.productEditBrandLabel,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.cardDetailsTitle,
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _ingredients,
            textCapitalization: TextCapitalization.sentences,
            minLines: 1,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: l10n.cardDetailsIngredients,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _allergens,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.cardDetailsAllergens,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _quantity,
            decoration: InputDecoration(
              labelText: l10n.cardDetailsQuantity,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _categories,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.cardDetailsCategories,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _manufacturer,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: l10n.cardDetailsManufacturer,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _origin,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.cardDetailsOrigin,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _busy ? null : _save,
            icon: const Icon(Icons.check),
            label: Text(l10n.productEditSave),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _busy ? null : _deleteProduct,
            style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error),
            icon: const Icon(Icons.delete_outline),
            label: Text(l10n.productDeleteAction),
          ),
        ],
      ),
    );
  }
}
