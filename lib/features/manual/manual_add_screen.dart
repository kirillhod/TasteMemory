import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/tastememory_repository.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/search/product_search.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/photo_pick_flow.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../core/ui/app_error.dart';

/// S8 "Ручное добавление": photo (compressed, optional) + name, optional extra
/// code binding and a duplicate suggestion (D4 flow). No OCR (SPEC §7).
///
/// Pops with the created (or selected existing) product ref, or `null` on
/// cancel; the caller opens the product card.
class ManualAddScreen extends ConsumerStatefulWidget {
  const ManualAddScreen({
    super.key,
    this.initialName = '',
    this.initialGtin,
    this.initialCode,
    this.initialCodeKind = CodeKind.extra,
    this.codeLocked = false,
    this.initialPhotoPath,
  });

  final String initialName;

  /// When set, the product is created as a barcoded (OFF-space) product with
  /// this GTIN-14 and the chosen photo.
  final String? initialGtin;

  /// Pre-filled auxiliary code (e.g. a weighted code being bound to a new product).
  final String? initialCode;
  final CodeKind initialCodeKind;
  final bool codeLocked;

  /// Photo already picked before opening the form (e.g. scan → add with photo).
  final String? initialPhotoPath;

  @override
  ConsumerState<ManualAddScreen> createState() => _ManualAddScreenState();
}

class _ManualAddScreenState extends ConsumerState<ManualAddScreen> {
  late final TextEditingController _name;
  late final TextEditingController _brand;
  late final TextEditingController _code;
  String? _photoPath;
  bool _nameError = false;
  bool _busy = false;

  late final TasteMemoryRepository _repo;
  final Set<String> _ownedPhotos = <String>{};
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(repositoryProvider);
    _name = TextEditingController(text: widget.initialName);
    _brand = TextEditingController();
    _code = TextEditingController(text: widget.initialCode ?? '');
    _photoPath = widget.initialPhotoPath;
    final String? initialPhoto = widget.initialPhotoPath;
    if (initialPhoto != null && initialPhoto.isNotEmpty) {
      _ownedPhotos.add(initialPhoto);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _brand.dispose();
    _code.dispose();
    if (!_saved) {
      for (final String path in _ownedPhotos) {
        unawaited(_repo.discardUnreferencedPhoto(path));
      }
    }
    super.dispose();
  }

  void _discardOwnedPhoto(String? path) {
    if (path == null || !_ownedPhotos.remove(path)) {
      return;
    }
    unawaited(_repo.discardUnreferencedPhoto(path));
  }

  Future<void> _pickPhoto() async {
    final String? path = await pickProductPhotoFlow(context, ref);
    if (path != null && mounted) {
      final String? previous = _photoPath;
      _discardOwnedPhoto(previous == path ? null : previous);
      _ownedPhotos.add(path);
      setState(() => _photoPath = path);
    }
  }

  void _removePhoto() {
    final String? previous = _photoPath;
    setState(() => _photoPath = null);
    _discardOwnedPhoto(previous);
  }

  /// Returns the other product that already owns [code] (via an alias or as a
  /// product key/GTIN). A code already owned by [allowedRef] is not a conflict.
  Future<Product?> _codeConflict(String code, {String? allowedRef}) async {
    if (code.isEmpty) {
      return null;
    }
    final repo = ref.read(repositoryProvider);
    final String? ownerRef = await repo.lookupProductRef(code);
    if (ownerRef == null || ownerRef == allowedRef) {
      return null;
    }
    return repo.productByRef(ownerRef);
  }

  Future<void> _bindAndOpenExisting(Product existing) async {
    if (_busy) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    final String code = _code.text.trim();
    setState(() => _busy = true);
    try {
      if (code.isNotEmpty) {
        final Product? conflict = await _codeConflict(code, allowedRef: existing.ref);
        if (conflict != null) {
          if (!mounted) {
            return;
          }
          setState(() => _busy = false);
          messenger.showSnackBar(SnackBar(content: Text(l10n.codeTaken(conflict.name))));
          return;
        }
        await ref.read(repositoryProvider).bindCode(
          code: code,
          productRef: existing.ref,
          kind: widget.initialCodeKind,
        );
      }
      navigator.pop(existing.ref);
      messenger.showSnackBar(SnackBar(content: Text(l10n.codeBound(existing.name))));
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _busy = false);
      messenger.showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, error))));
    }
  }

  Future<void> _save() async {
    if (_busy) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    final String typedName = _name.text.trim();
    final String code = _code.text.trim();

    if (typedName.isEmpty) {
      setState(() => _nameError = true);
      return;
    }
    setState(() {
      _nameError = false;
      _busy = true;
    });

    try {
      final repo = ref.read(repositoryProvider);
      // A code already owned by another product (bound alias or product
      // key/GTIN) must not be silently stolen.
      final Product? conflict = await _codeConflict(code, allowedRef: widget.initialGtin);
      if (conflict != null) {
        if (!mounted) {
          return;
        }
        setState(() => _busy = false);
        messenger.showSnackBar(SnackBar(content: Text(l10n.codeTaken(conflict.name))));
        return;
      }

      final Product product;
      if (widget.initialGtin != null) {
        product = await repo.quickAddProduct(
          gtin14: widget.initialGtin,
          name: typedName,
          brand: _brand.text,
          photoPath: _photoPath,
        );
        if (code.isNotEmpty) {
          await repo.bindCode(code: code, productRef: product.ref, kind: widget.initialCodeKind);
        }
        unawaited(ref.read(offEnricherProvider).enrich(product.ref));
      } else {
        product = await repo.createManualProduct(
          name: typedName,
          brand: _brand.text,
          photoPath: _photoPath,
          bindCode: code.isEmpty ? null : code,
          bindKind: widget.initialCodeKind,
        );
      }
      if (!mounted) {
        return;
      }
      _saved = true;
      messenger.showSnackBar(SnackBar(content: Text(l10n.manualSaved)));
      navigator.pop(product.ref);
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _busy = false);
      messenger.showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, error))));
    }
  }

  /// Best duplicate suggestion for the typed name (ignored for barcode adds
  /// with the same explicit GTIN). Uses only name and brand, never notes or
  /// codes, and never merges automatically.
  Product? _suggestion(List<Product> products) {
    if (_name.text.trim().length < 3) {
      return null;
    }
    final ProductSearchQuery query = ProductSearchQuery.parse(_name.text);
    if (query.isEmpty) {
      return null;
    }
    Product? best;
    int bestScore = -1;
    for (final Product p in products) {
      if (p.gtin != null && p.gtin == widget.initialGtin) {
        continue;
      }
      final int? score = query.scoreProduct(p, includeDetails: false);
      if (score != null && score > bestScore) {
        best = p;
        bestScore = score;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final List<Product> products = ref.watch(productsProvider).value ?? const <Product>[];
    final Product? similar = _suggestion(products);
    final String code = _code.text.trim();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.manualTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          if (_photoPath != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.md),
              child: Image.file(
                File(_photoPath!),
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (BuildContext _, Object _, StackTrace? _) => Container(
                  height: 120,
                  color: theme.colorScheme.surfaceContainerHighest,
                  alignment: Alignment.center,
                  child: const Icon(Icons.broken_image_outlined, size: 40),
                ),
              ),
            ),
          if (_photoPath != null) const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              OutlinedButton.icon(
                onPressed: _pickPhoto,
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(_photoPath == null ? l10n.manualPhotoPick : l10n.manualPhotoChange),
              ),
              if (_photoPath != null)
                TextButton.icon(
                  onPressed: _removePhoto,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.manualPhotoRemove),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(l10n.manualPhotoNote, style: theme.textTheme.bodySmall),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.manualNameLabel,
              hintText: l10n.manualNameHint,
              helperText: l10n.manualNameHelper,
              helperMaxLines: 3,
              errorText: _nameError ? l10n.manualNameRequired : null,
            ),
            onChanged: (_) => setState(() => _nameError = false),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _brand,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: l10n.productEditBrandLabel,
            ),
          ),
          if (similar != null) ...<Widget>[
            const SizedBox(height: 12),
            Card(
              margin: EdgeInsets.zero,
              color: theme.colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.manualSimilarTitle,
                      style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: <Widget>[
                        Expanded(child: Text(similar.name, style: theme.textTheme.bodyLarge)),
                        TextButton(
                          onPressed: _busy ? null : () => Navigator.of(context).pop(similar.ref),
                          child: Text(l10n.manualSimilarOpen(similar.name)),
                        ),
                      ],
                    ),
                    if (code.isNotEmpty)
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.tonal(
                          onPressed: _busy ? null : () => _bindAndOpenExisting(similar),
                          child: Text(l10n.manualBindExisting(similar.name)),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          if (widget.initialGtin != null) ...<Widget>[
            Text(
              l10n.unknownCodeLabel(widget.initialGtin!),
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _code,
            readOnly: widget.codeLocked,
            keyboardType: TextInputType.visiblePassword,
            decoration: InputDecoration(
              labelText: l10n.manualCodeLabel,
              hintText: l10n.manualCodeHint,
              helperText: widget.codeLocked ? l10n.manualCodeFixed : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _busy ? null : _save,
            icon: const Icon(Icons.check),
            label: Text(l10n.manualSave),
          ),
        ],
      ),
    );
  }
}
