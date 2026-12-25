import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/barcode/code_resolver.dart';
import '../../../core/files/photo_picker.dart';
import '../../../core/models/models.dart';
import '../../../core/providers.dart';
import '../../../core/ui/photo_source_sheet.dart';
import '../../../core/ui/product_thumb.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../manual/manual_add_screen.dart';
import '../../verdict/presentation/product_card_screen.dart';

/// S3 state (c) for an unknown code: quick add (OFF enrichment runs in the
/// background), manual add with photo, or — for weighted prefix-2 codes — D5
/// binding to an existing product / creation of a new one.
class UnknownProductScreen extends ConsumerStatefulWidget {
  const UnknownProductScreen({super.key, required this.code});

  final ProductCode code;

  @override
  ConsumerState<UnknownProductScreen> createState() => _UnknownProductScreenState();
}

class _UnknownProductScreenState extends ConsumerState<UnknownProductScreen> {
  final TextEditingController _name = TextEditingController();
  bool _busy = false;

  bool get _isWeight => widget.code is WeightProductCode;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String _fallbackName(AppLocalizations l10n) {
    final String key = widget.code.lookupKey;
    final String suffix = key.length > 4 ? key.substring(key.length - 4) : key;
    return l10n.fallbackProductName(suffix);
  }

  Future<void> _openProduct(String productRef) {
    return Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (BuildContext _) => ProductCardScreen(productRef: productRef)),
    );
  }

  Future<void> _addGtin() async {
    if (_busy) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final GtinProductCode code = widget.code as GtinProductCode;
    final String name = _name.text.trim().isEmpty ? _fallbackName(l10n) : _name.text.trim();
    setState(() => _busy = true);
    try {
      final Product product = await ref
          .read(repositoryProvider)
          .quickAddProduct(gtin14: code.gtin14, name: name);
      // OFF enrichment is fire-and-forget: the card never waits for the network.
      unawaited(ref.read(offEnricherProvider).enrich(product.ref));
      if (!mounted) {
        return;
      }
      messenger.showSnackBar(SnackBar(content: Text(l10n.manualSaved)));
      await _openProduct(product.ref);
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _busy = false);
      messenger.showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _addGtinWithPhoto() async {
    final GtinProductCode code = widget.code as GtinProductCode;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    // Pick the photo right here so the manual form opens with it already attached.
    final PhotoSource? source = await showPhotoSourceSheet(context);
    if (source == null || !mounted) {
      return;
    }
    final String? picked = await _pickPhoto(source, messenger, l10n);
    if (picked == null || !mounted) {
      return;
    }
    final String? created = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (BuildContext _) => ManualAddScreen(
          initialGtin: code.gtin14,
          initialName: _name.text.trim(),
          initialPhotoPath: picked,
        ),
      ),
    );
    if (created != null && mounted) {
      await _openProduct(created);
    }
  }

  Future<String?> _pickPhoto(
    PhotoSource source,
    ScaffoldMessengerState messenger,
    AppLocalizations l10n,
  ) async {
    try {
      return await ref.read(photoPickerProvider).pickAndCompress(source: source);
    } on Object {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.manualPhotoFailed)));
      }
      return null;
    }
  }

  Future<void> _addWeightAsNew() async {
    if (_busy) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final WeightProductCode code = widget.code as WeightProductCode;
    final String name = _name.text.trim().isEmpty ? _fallbackName(l10n) : _name.text.trim();
    setState(() => _busy = true);
    try {
      final Product product = await ref
          .read(repositoryProvider)
          .createManualProduct(name: name, bindCode: code.code, bindKind: CodeKind.weight);
      if (!mounted) {
        return;
      }
      messenger.showSnackBar(SnackBar(content: Text(l10n.manualSaved)));
      await _openProduct(product.ref);
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _busy = false);
      messenger.showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _bindWeightToExisting() async {
    final WeightProductCode code = widget.code as WeightProductCode;
    final Product? selected = await showModalBottomSheet<Product>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
        child: SizedBox(
          height: MediaQuery.sizeOf(sheetContext).height * 0.72,
          child: const _ProductPickerSheet(),
        ),
      ),
    );
    if (selected == null || !mounted) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(repositoryProvider).bindCode(code: code.code, productRef: selected.ref, kind: CodeKind.weight);
      if (!mounted) {
        return;
      }
      messenger.showSnackBar(SnackBar(content: Text(l10n.codeBound(selected.name))));
      await _openProduct(selected.ref);
    } on Object catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final String codeLabel = _isWeight ? (widget.code as WeightProductCode).code : (widget.code as GtinProductCode).gtin14;

    return Scaffold(
      appBar: AppBar(title: Text(_isWeight ? l10n.unknownWeightTitle : l10n.unknownTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: <Widget>[
                Icon(Icons.qr_code_2, color: theme.colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.unknownCodeLabel(codeLabel),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_isWeight) ...<Widget>[
            Text(l10n.unknownWeightBody(codeLabel), style: theme.textTheme.bodyMedium?.copyWith(height: 1.4)),
            const SizedBox(height: 14),
          ],
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.unknownNameHint,
              helperText: _isWeight ? null : l10n.unknownNameHelper,
              helperMaxLines: 3,
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (_) => _isWeight ? _addWeightAsNew() : _addGtin(),
          ),
          const SizedBox(height: 16),
          if (_isWeight) ...<Widget>[
            FilledButton.icon(
              onPressed: _busy ? null : _addWeightAsNew,
              icon: const Icon(Icons.add),
              label: Text(l10n.unknownCreateNew),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _busy ? null : _bindWeightToExisting,
              icon: const Icon(Icons.link),
              label: Text(l10n.unknownBindExisting),
            ),
          ] else ...<Widget>[
            FilledButton.icon(
              onPressed: _busy ? null : _addGtin,
              icon: const Icon(Icons.add),
              label: Text(l10n.unknownAddButton),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _busy ? null : _addGtinWithPhoto,
              icon: const Icon(Icons.add_a_photo_outlined),
              label: Text(l10n.unknownAddWithPhoto),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProductPickerSheet extends ConsumerStatefulWidget {
  const _ProductPickerSheet();

  @override
  ConsumerState<_ProductPickerSheet> createState() => _ProductPickerSheetState();
}

class _ProductPickerSheetState extends ConsumerState<_ProductPickerSheet> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final List<Product> all = ref.watch(productsProvider).value ?? const <Product>[];
    final String q = _search.text.trim().toLowerCase();
    final List<Product> visible = all
        .where((Product p) => q.isEmpty || p.name.toLowerCase().contains(q) || (p.brand ?? '').toLowerCase().contains(q))
        .toList()
      ..sort((Product a, Product b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return SafeArea(
      child: Column(
        children: <Widget>[
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.unknownBindSearchHint,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          Expanded(
            child: visible.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(l10n.unknownBindEmpty, textAlign: TextAlign.center),
                    ),
                  )
                : ListView.builder(
                    itemCount: visible.length,
                    itemBuilder: (BuildContext context, int index) {
                      final Product product = visible[index];
                      return ListTile(
                        leading: ProductThumb(product: product, size: 44),
                        title: Text(product.name),
                        subtitle: product.gtin == null ? null : Text(product.gtin!),
                        onTap: () => Navigator.of(context).pop(product),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
