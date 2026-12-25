import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/files/photo_picker.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/ui/photo_source_sheet.dart';
import '../../l10n/generated/app_localizations.dart';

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
  late final TextEditingController _code;
  String? _photoPath;
  bool _nameError = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initialName);
    _code = TextEditingController(text: widget.initialCode ?? '');
    _photoPath = widget.initialPhotoPath;
  }

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    super.dispose();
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
      messenger.showSnackBar(SnackBar(content: Text(error.toString())));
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
      // A code already bound to another product must not be silently stolen.
      if (code.isNotEmpty) {
        final CodeAlias? existing = await repo.aliasByCode(code);
        if (existing != null && existing.productRef != widget.initialGtin) {
          final Product? other = await repo.productByRef(existing.productRef);
          if (other != null) {
            if (!mounted) {
              return;
            }
            setState(() => _busy = false);
            messenger.showSnackBar(SnackBar(content: Text(l10n.codeTaken(other.name))));
            return;
          }
        }
      }

      final Product product;
      if (widget.initialGtin != null) {
        product = await repo.quickAddProduct(
          gtin14: widget.initialGtin,
          name: typedName,
          photoPath: _photoPath,
        );
        if (code.isNotEmpty) {
          await repo.bindCode(code: code, productRef: product.ref, kind: widget.initialCodeKind);
        }
        unawaited(ref.read(offEnricherProvider).enrich(product.ref));
      } else {
        product = await repo.createManualProduct(
          name: typedName,
          photoPath: _photoPath,
          bindCode: code.isEmpty ? null : code,
          bindKind: widget.initialCodeKind,
        );
      }
      if (!mounted) {
        return;
      }
      messenger.showSnackBar(SnackBar(content: Text(l10n.manualSaved)));
      navigator.pop(product.ref);
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _busy = false);
      messenger.showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  /// Best duplicate suggestion for the typed name (ignored for barcode adds
  /// with an explicit GTIN unless names match strongly).
  Product? _suggestion(List<Product> products, AppLocalizations l10n) {
    final String q = _name.text.trim().toLowerCase();
    if (q.length < 3) {
      return null;
    }
    for (final Product p in products) {
      if (p.gtin != null && p.gtin == widget.initialGtin) {
        continue;
      }
      final String n = p.name.toLowerCase();
      if (n == q || n.contains(q) || q.contains(n)) {
        return p;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final List<Product> products = ref.watch(productsProvider).value ?? const <Product>[];
    final Product? similar = _suggestion(products, l10n);
    final String code = _code.text.trim();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.manualTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          if (_photoPath != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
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
                  onPressed: () => setState(() => _photoPath = null),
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
              errorText: _nameError ? l10n.manualNameRequired : null,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() => _nameError = false),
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
              border: const OutlineInputBorder(),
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
