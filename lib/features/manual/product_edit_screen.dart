import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/files/photo_picker.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/ui/photo_source_sheet.dart';
import '../../core/ui/product_thumb.dart';
import '../../l10n/generated/app_localizations.dart';

/// Edits product info after creation: name, brand and photo (camera or gallery).
/// The product key (`ref`) never changes, so verdicts and codes stay attached.
class ProductEditScreen extends ConsumerStatefulWidget {
  const ProductEditScreen({super.key, required this.productRef});

  final String productRef;

  @override
  ConsumerState<ProductEditScreen> createState() => _ProductEditScreenState();
}

class _ProductEditScreenState extends ConsumerState<ProductEditScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _brand = TextEditingController();
  bool _seeded = false;
  String? _photoPath;
  bool _nameError = false;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _brand.dispose();
    super.dispose();
  }

  void _seed(Product product) {
    if (_seeded) {
      return;
    }
    _seeded = true;
    _name.text = product.name;
    _brand.text = product.brand ?? '';
    _photoPath = product.photoPath;
  }

  Future<void> _pickPhoto() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final PhotoSource? source = await showPhotoSourceSheet(context);
    if (source == null || !mounted) {
      return;
    }
    try {
      final String? path = await ref.read(photoPickerProvider).pickAndCompress(source: source);
      if (path != null && mounted) {
        setState(() => _photoPath = path);
      }
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.manualPhotoFailed)));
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
      messenger.showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _deleteProduct() async {
    if (_busy) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(l10n.productDeleteTitle),
        content: Text(l10n.productDeleteBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.productDeleteConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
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
      messenger.showSnackBar(SnackBar(content: Text(error.toString())));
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
