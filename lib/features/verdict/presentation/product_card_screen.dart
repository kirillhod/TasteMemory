import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/setting_keys.dart';
import '../../../core/data/view_models.dart';
import '../../../core/models/models.dart';
import '../../../core/providers.dart';
import '../../../core/ui/product_thumb.dart';
import '../../../core/ui/profile_avatar.dart';
import '../../../core/ui/verdict_style.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../catalog/domain/catalog_view.dart';
import '../../group/widgets/context_switcher.dart';
import '../../manual/product_edit_screen.dart';
import '../../shopping/presentation/shopping_actions.dart';

/// S3 product card.
///
/// * (a) I have a verdict in the active space: banner, stars, note, family
///   opinions, lock (D2) and delete (D3).
/// * (b) No verdict of mine: one-tap verdict buttons + "На пробу".
/// * (c) Unknown product: [UnknownProductScreen] before this screen exists.
class ProductCardScreen extends ConsumerStatefulWidget {
  const ProductCardScreen({super.key, required this.productRef});

  final String productRef;

  @override
  ConsumerState<ProductCardScreen> createState() => _ProductCardScreenState();
}

class _ProductCardScreenState extends ConsumerState<ProductCardScreen> {
  final TextEditingController _note = TextEditingController();
  String? _noteSpace;
  bool _noteLoaded = false;
  String _savedNote = '';
  bool _busy = false;

  bool get _hasUnsavedNote =>
      _noteLoaded && _note.text.trim() != _savedNote.trim();

  @override
  void initState() {
    super.initState();
    _note.addListener(_onNoteChanged);
  }

  @override
  void dispose() {
    _note.removeListener(_onNoteChanged);
    _note.dispose();
    super.dispose();
  }

  /// Keeps PopScope.canPop in sync while the user types in the note field.
  void _onNoteChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  /// Loads the note from the verdict once per space (or when data first
  /// arrives). Later verdict updates (stars, value) keep the typed text.
  void _syncNote(Space space, Verdict? mine, {required bool ready}) {
    if (!ready) {
      return;
    }
    if (_noteLoaded && _noteSpace == space.name) {
      return;
    }
    final String text = mine?.note ?? '';
    _noteSpace = space.name;
    _noteLoaded = true;
    _savedNote = text.trim();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (_note.text != text) {
        _note.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
        // The controller listener rebuilds so PopScope.canPop reflects the
        // freshly loaded note.
      }
    });
  }

  String? get _noteText {
    final String text = _note.text.trim();
    return text.isEmpty ? null : text;
  }

  static String? _displayText(String? value) {
    final String? trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  void _snack(String text) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _put(VerdictValue value, {int? stars}) async {
    if (_busy) {
      return;
    }
    _busy = true;
    try {
      await ref.read(repositoryProvider).putVerdict(
        productRef: widget.productRef,
        space: ref.read(writeSpaceProvider),
        value: value,
        stars: stars,
        note: _noteText,
      );
      _savedNote = _noteText ?? '';
    } on Object catch (error) {
      _snack(error.toString());
    } finally {
      _busy = false;
    }
  }

  Future<void> _saveNote(Verdict mine) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    await _put(mine.value, stars: mine.stars);
    _snack(l10n.cardNoteSaved);
  }

  Future<String?> _askUnsavedNote({required bool hasVerdict}) {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext ctx) {
        final AppLocalizations l10n = AppLocalizations.of(ctx);
        return AlertDialog(
          title: Text(l10n.cardUnsavedNoteTitle),
          content: Text(hasVerdict ? l10n.cardUnsavedNoteBody : l10n.cardUnsavedNoteNoVerdict),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop('stay'),
              child: Text(l10n.cardUnsavedNoteStay),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop('discard'),
              child: Text(l10n.cardUnsavedNoteDiscard),
            ),
            if (hasVerdict)
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop('save'),
                child: Text(l10n.cardSaveNote),
              ),
          ],
        );
      },
    );
  }

  Future<void> _confirmLeave(Verdict? mine) async {
    // PopScope's canPop may be stale for a frame; never ask about a note that
    // matches the loaded/saved text.
    if (!_hasUnsavedNote) {
      if (mounted) {
        Navigator.of(context).pop();
      }
      return;
    }
    final String? action = await _askUnsavedNote(hasVerdict: mine != null);
    if (!mounted || action == null || action == 'stay') {
      return;
    }
    if (action == 'save' && mine != null) {
      await _saveNote(mine);
      if (!mounted || _hasUnsavedNote) {
        return;
      }
    }
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _changeSpace(Space target, Space current, Verdict? mine) async {
    if (target == current) {
      return;
    }
    if (_hasUnsavedNote) {
      final String? action = await _askUnsavedNote(hasVerdict: mine != null);
      if (!mounted || action == null || action == 'stay') {
        return;
      }
      if (action == 'save' && mine != null) {
        await _saveNote(mine);
        if (!mounted || _hasUnsavedNote) {
          return;
        }
      }
    }
    if (mounted) {
      ref.read(spaceSelectionProvider.notifier).select(target);
    }
  }

  Future<void> _shareProduct(
    Product product,
    Space sourceSpace,
    String? sourceGroupId,
    List<GroupManifest> targets,
  ) async {
    final GroupManifest? target = await showModalBottomSheet<GroupManifest>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        final AppLocalizations l10n = AppLocalizations.of(sheetContext);
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(l10n.transferProductTitle, style: Theme.of(sheetContext).textTheme.titleMedium),
              ),
              for (final GroupManifest g in targets)
                ListTile(
                  leading: const Icon(Icons.group_outlined),
                  title: Text(g.name, overflow: TextOverflow.ellipsis),
                  onTap: () => Navigator.of(sheetContext).pop(g),
                ),
            ],
          ),
        );
      },
    );
    if (target == null || !mounted) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    try {
      await ref.read(repositoryProvider).transferProductToGroup(
        productRef: product.ref,
        targetGroupId: target.groupId,
        sourceSpace: sourceSpace,
        sourceGroupId: sourceGroupId,
      );
      if (mounted) {
        _snack(l10n.transferProductDone(target.name));
      }
    } on Object catch (error) {
      if (mounted) {
        _snack(l10n.transferProductFailed(error.toString()));
      }
    }
  }

  Future<void> _openEdit(Product product) async {
    final bool? deleted = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext _) => ProductEditScreen(productRef: product.ref),
      ),
    );
    if (deleted == true && mounted && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _delete(Space space) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(l10n.cardDeleteTitle),
        content: Text(l10n.cardDeleteBody(spaceLabel(l10n, space))),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: verdictColor(VerdictValue.never)),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.cardDeleteConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    await ref.read(repositoryProvider).deleteVerdict(productRef: widget.productRef, space: space);
    _note.clear();
    _savedNote = '';
    _snack(l10n.cardVerdictDeleted);
  }

  Future<void> _lock() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool warned = ref.read(settingsProvider).value?[SettingKeys.lockWarned] == '1';
    if (!warned) {
      final bool? confirmed = await showDialog<bool>(
        context: context,
        builder: (BuildContext ctx) => AlertDialog(
          icon: const Icon(Icons.lock_outline),
          title: Text(l10n.d2Title),
          content: SingleChildScrollView(child: Text(l10n.d2Body, style: const TextStyle(height: 1.4))),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(l10n.d2Confirm),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) {
        return;
      }
    }
    final bool locked = await ref.read(repositoryProvider).lockVerdictToPersonal(productRef: widget.productRef);
    _snack(locked ? l10n.cardLockedMessage : l10n.cardNoVerdict);
  }

  Future<void> _toggleTry(bool inQueue) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final repo = ref.read(repositoryProvider);
    if (inQueue) {
      await repo.removeTryItem(widget.productRef);
      _snack(l10n.cardTryRemoved);
    } else {
      await repo.addTryItem(widget.productRef);
      _snack(l10n.cardTryAdded);
    }
  }

  Future<void> _mergeInto(Product current) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Product> products = ref.read(productsProvider).value ?? const <Product>[];
    final List<Product> candidates = products
        .where((Product p) => p.gtin == null && p.ref != current.ref)
        .toList()
      ..sort((Product a, Product b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    final Product? drop = await showModalBottomSheet<Product>(
      context: context,
      builder: (BuildContext ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(l10n.cardMergeHint, style: Theme.of(ctx).textTheme.titleSmall),
            ),
            if (candidates.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.cardMergeEmpty, textAlign: TextAlign.center),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: <Widget>[
                    for (final Product product in candidates)
                      ListTile(
                        leading: ProductThumb(product: product, size: 44),
                        title: Text(product.name),
                        onTap: () => Navigator.of(ctx).pop(product),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (drop == null || !mounted) {
      return;
    }
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(l10n.cardMergeConfirmTitle),
        content: Text(l10n.cardMergeConfirmBody(drop.name, current.name)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.cardMergeConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    try {
      await ref.read(repositoryProvider).mergeProducts(keepRef: current.ref, dropRef: drop.ref);
      _snack(l10n.cardMergeDone);
    } on Object catch (error) {
      _snack(error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ProductCardData? data = ref.watch(productCardProvider(widget.productRef));
    final AuthorProfile? me = ref.watch(myProfileProvider);
    final Space space = ref.watch(writeSpaceProvider);
    final GroupManifest? manifest = ref.watch(manifestProvider);
    final List<GroupManifest> allGroups = ref.watch(manifestsProvider);
    final String? activeGroupId = ref.watch(activeGroupIdProvider);
    final bool canWriteGroup = ref.watch(canWriteGroupProvider);
    final GroupMember? myMember = me == null ? null : manifest?.memberById(me.id);
    final bool groupReadOnly = space == Space.group && !canWriteGroup;
    final bool ready = ref.watch(dataReadyProvider);

    if (data == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.cardTitle)),
        body: Center(
          child: ready ? Text(l10n.cardNotFound) : const CircularProgressIndicator(),
        ),
      );
    }

    final Product product = data.product;
    final Verdict? mine = me == null ? null : data.verdictOf(me.id, space);
    _syncNote(space, mine, ready: me != null);
    final DateTime now = DateTime.now();
    final List<Verdict> familyOpinions = space == Space.group
        ? data.verdicts
              .where((Verdict v) => !v.deleted && v.space == Space.group && v.authorId != me?.id)
              .toList()
        : const <Verdict>[];
    final List<GroupManifest> transferTargets = allGroups
        .where((GroupManifest g) => !(space == Space.group && g.groupId == activeGroupId))
        .toList();
    final bool canTransfer = mine != null && transferTargets.isNotEmpty;
    final String contextName = activeContextName(context, space, manifest);
    final String? detailIngredients = _displayText(product.ingredients);
    final String? detailAllergens = _displayText(product.allergens);
    final String? detailQuantity = _displayText(product.quantity);
    final String? detailCategories = _displayText(product.categories);
    final String? detailManufacturer =
        _displayText(product.manufacturer) ?? _displayText(product.brand);
    final String? detailOrigin = _displayText(product.origin);
    final List<(String, String)> productDetails = <(String, String)>[
      if (detailIngredients != null) (l10n.cardDetailsIngredients, detailIngredients),
      if (detailAllergens != null) (l10n.cardDetailsAllergens, detailAllergens),
      if (detailQuantity != null) (l10n.cardDetailsQuantity, detailQuantity),
      if (detailCategories != null) (l10n.cardDetailsCategories, detailCategories),
      if (detailManufacturer != null) (l10n.cardDetailsManufacturer, detailManufacturer),
      if (detailOrigin != null) (l10n.cardDetailsOrigin, detailOrigin),
    ];

    return PopScope(
      canPop: !_hasUnsavedNote,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) {
          unawaited(_confirmLeave(mine));
        }
      },
      child: Scaffold(
      appBar: AppBar(
        title: Text(l10n.cardTitle),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.shoppingAddToAction,
            icon: const Icon(Icons.playlist_add),
            onPressed: () => unawaited(
              addProductToShoppingListFlow(context, ref, productRef: widget.productRef),
            ),
          ),
          IconButton(
            tooltip: l10n.productEditTitle,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => unawaited(_openEdit(product)),
          ),
          if (product.gtin == null || canTransfer)
            PopupMenuButton<String>(
              onSelected: (String value) {
                if (value == 'merge') {
                  unawaited(_mergeInto(product));
                } else if (value == 'transfer') {
                  unawaited(
                    _shareProduct(
                      product,
                      space,
                      space == Space.group ? activeGroupId : null,
                      transferTargets,
                    ),
                  );
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                if (product.gtin == null)
                  PopupMenuItem<String>(value: 'merge', child: Text(l10n.cardMergeAction)),
                if (canTransfer)
                  PopupMenuItem<String>(value: 'transfer', child: Text(l10n.transferProductAction)),
              ],
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ProductThumb(product: product, size: 72),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      product.name,
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (product.brand != null && product.brand!.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(product.brand!, style: theme.textTheme.bodyMedium),
                    ],
                    if (product.gtin != null) ...<Widget>[
                      const SizedBox(height: 4),
                      Text(
                        l10n.unknownCodeLabel(product.gtin!),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.outline,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (product.imageUrl != null) ...<Widget>[
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Icon(Icons.info_outline, size: 14, color: theme.colorScheme.outline),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.cardOffAttribution,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                      color: theme.colorScheme.outline,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (manifest != null) ...<Widget>[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<Space>(
                segments: <ButtonSegment<Space>>[
                  ButtonSegment<Space>(
                    value: Space.personal,
                    icon: const Icon(Icons.lock_outline, size: 18),
                    label: Text(l10n.spacePersonal),
                  ),
                  ButtonSegment<Space>(
                    value: Space.group,
                    icon: const Icon(Icons.group_outlined, size: 18),
                    label: Text(l10n.spaceGroup),
                  ),
                ],
                selected: <Space>{space},
                onSelectionChanged: (Set<Space> selection) {
                  unawaited(_changeSpace(selection.first, space, mine));
                },
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Icon(
                space == Space.personal ? Icons.lock_outline : Icons.group_outlined,
                size: 16,
                color: theme.colorScheme.outline,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.contextTargetLabel(contextName),
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
                ),
              ),
            ],
          ),
          if (productDetails.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 12),
                childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                leading: Icon(Icons.info_outline, color: theme.colorScheme.primary),
                title: Text(
                  l10n.cardDetailsTitle,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                children: <Widget>[
                  for (var i = 0; i < productDetails.length; i++) ...<Widget>[
                    if (i > 0) const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            productDetails[i].$1,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.outline,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            productDetails[i].$2,
                            style: theme.textTheme.bodyMedium?.copyWith(height: 1.35),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (groupReadOnly) ...<Widget>[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: <Widget>[
                  Icon(Icons.lock_outline, size: 18, color: theme.colorScheme.outline),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      myMember?.leftAt != null ? l10n.groupLeftNotice : l10n.roleViewerNotice,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          if (mine != null) ...<Widget>[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: verdictColor(mine.value),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: <Widget>[
                  Icon(verdictIcon(mine.value), color: Colors.white, size: 30),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.cardMyVerdict,
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          verdictTitle(l10n, mine.value),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(l10n.cardChangeVerdict, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final VerdictValue value in VerdictValue.values)
                  _VerdictButton(
                    value: value,
                    selected: mine.value == value,
                    onTap: groupReadOnly ? null : () => _put(value, stars: mine.stars),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: <Widget>[
                for (var star = 1; star <= 5; star++)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: groupReadOnly
                        ? null
                        : () => _put(mine.value, stars: mine.stars == star ? null : star),
                    icon: Icon(
                      star <= (mine.stars ?? 0) ? Icons.star_rounded : Icons.star_border_rounded,
                      color: star <= (mine.stars ?? 0)
                          ? const Color(0xFFF9A825)
                          : theme.colorScheme.outline,
                    ),
                  ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${mine.stars ?? 0}/5',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
                  ),
                ),
              ],
            ),
            TextField(
              controller: _note,
              enabled: !groupReadOnly,
              minLines: 1,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: l10n.cardNoteHint,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: groupReadOnly ? null : () => _saveNote(mine),
                icon: const Icon(Icons.save_outlined, size: 18),
                label: Text(l10n.cardSaveNote),
              ),
            ),
          ] else ...<Widget>[
            Text(
              l10n.cardNoVerdict,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(l10n.cardChooseVerdict, style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final VerdictValue value in VerdictValue.values)
                  _VerdictButton(
                    value: value,
                    selected: false,
                    onTap: groupReadOnly ? null : () => _put(value),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _note,
              enabled: !groupReadOnly,
              minLines: 1,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: l10n.cardNoteHint,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 6),
          ],
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => _toggleTry(data.inTryQueue),
              icon: Icon(data.inTryQueue ? Icons.playlist_remove : Icons.restaurant_menu),
              label: Text(data.inTryQueue ? l10n.cardTryRemove : l10n.cardTryAdd),
            ),
          ),
          if (mine != null) ...<Widget>[
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: <Widget>[
                if (space == Space.group)
                  TextButton.icon(
                    onPressed: groupReadOnly ? null : _lock,
                    icon: const Icon(Icons.lock_outline, size: 18),
                    label: Text(l10n.cardLock),
                  ),
                TextButton.icon(
                  onPressed: groupReadOnly ? null : () => _delete(space),
                  style: TextButton.styleFrom(foregroundColor: verdictColor(VerdictValue.never)),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: Text(l10n.cardDelete),
                ),
              ],
            ),
          ],
          if (data.aliases.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            Text(l10n.cardAliasesTitle, style: theme.textTheme.labelLarge),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: <Widget>[
                for (final CodeAlias alias in data.aliases)
                  Chip(
                    avatar: const Icon(Icons.link, size: 16),
                    label: Text(
                      '${alias.code} · ${alias.kind == CodeKind.weight ? l10n.cardAliasWeight : l10n.cardAliasExtra}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ],
          if (space == Space.group) ...<Widget>[
            const SizedBox(height: 20),
            Text(
              l10n.cardGroupTitle,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            if (familyOpinions.isEmpty)
              Text(l10n.cardGroupEmpty, style: theme.textTheme.bodyMedium)
            else
              for (final Verdict opinion in familyOpinions)
                _FamilyOpinion(
                  verdict: opinion,
                  author: data.authors[opinion.authorId],
                  member: manifest?.memberById(opinion.authorId),
                  now: now,
                ),
          ],
        ],
      ),
      ),
    );
  }
}

class _VerdictButton extends StatelessWidget {
  const _VerdictButton({required this.value, required this.selected, required this.onTap});

  final VerdictValue value;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color color = verdictColor(value);
    return FilledButton.icon(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: selected ? color : color.withValues(alpha: 0.14),
        foregroundColor: selected || dark ? Colors.white : color,
        side: BorderSide(color: color.withValues(alpha: 0.5)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      icon: Icon(verdictIcon(value), size: 18),
      label: Text(
        verdictShort(l10n, value),
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _FamilyOpinion extends StatelessWidget {
  const _FamilyOpinion({
    required this.verdict,
    required this.author,
    required this.member,
    required this.now,
  });

  final Verdict verdict;
  final AuthorProfile? author;
  final GroupMember? member;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final String name = author?.name ?? member?.name ?? verdict.authorId;
    final String emoji = author?.emoji ?? member?.emoji ?? '🙂';
    final String? avatar = author?.avatar ?? member?.avatar;
    final bool left = member?.leftAt != null;
    final bool stale = isStaleAuthor(author, now);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              ProfileAvatar(
                emoji: emoji,
                avatar: avatar,
                size: 30,
                backgroundColor: left ? theme.colorScheme.surfaceContainerHighest : null,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      name,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (left)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          l10n.cardLeftBadge,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onErrorContainer,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  VerdictDot(value: verdict.value, size: 10),
                  const SizedBox(width: 5),
                  Text(
                    verdictShort(l10n, verdict.value),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ],
          ),
          if (verdict.stars != null) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              '${'★' * verdict.stars!}${'☆' * (5 - verdict.stars!)}',
              style: const TextStyle(color: Color(0xFFF9A825), letterSpacing: 1, fontSize: 16),
            ),
          ],
          if (verdict.note != null && verdict.note!.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: 4),
            Text('«${verdict.note!.trim()}»', style: theme.textTheme.bodyMedium),
          ],
          if (stale) ...<Widget>[
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(Icons.warning_amber_rounded, size: 16, color: Color(0xFFF9A825)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.cardFreshnessStale(name),
                    style: const TextStyle(fontSize: 12, color: Color(0xFFF9A825)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
