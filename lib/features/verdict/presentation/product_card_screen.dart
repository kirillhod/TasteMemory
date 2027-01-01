import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/setting_keys.dart';
import '../../../core/data/tastememory_repository.dart';
import '../../../core/data/view_models.dart';
import '../../../core/models/models.dart';
import '../../../core/off/off_enricher.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../../../core/ui/data_state_view.dart';
import '../../../core/ui/product_photo_viewer.dart';
import '../../../core/ui/product_thumb.dart';
import '../../../core/ui/profile_avatar.dart';
import '../../../core/ui/readable_width.dart';
import '../../../core/ui/status_badge.dart';
import '../../../core/ui/verdict_style.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../catalog/domain/catalog_view.dart';
import '../../group/widgets/context_switcher.dart';
import '../../manual/product_edit_screen.dart';
import '../../shopping/presentation/shopping_actions.dart';
import '../../../core/ui/app_error.dart';

part 'product_card/product_card_widgets.dart';

/// S3 product card.
///
/// * (a) I have a verdict in the active space: banner, stars, note, family
///   opinions, lock (D2) and delete (D3).
/// * (b) No verdict of mine: one-tap verdict buttons + "На пробу".
/// * (c) Unknown product: [UnknownProductScreen] before this screen exists.
class ProductCardScreen extends ConsumerStatefulWidget {
  const ProductCardScreen({
    super.key,
    required this.productRef,
    this.fromScanner = false,
  });

  final String productRef;

  /// Opened from the scanner/add-product flow: show a thumb-reachable
  /// "Add another" action that returns to the warm camera.
  final bool fromScanner;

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

  void _snack(String text) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<bool> _put(VerdictValue value, {int? stars}) async {
    if (_busy) {
      return false;
    }
    _busy = true;
    final AppLocalizations l10n = AppLocalizations.of(context);
    // Freeze the submitted text: typing during the DB write must not mark
    // unsaved characters as saved.
    final String? sentNote = _noteText;
    try {
      await ref.read(repositoryProvider).putVerdict(
        productRef: widget.productRef,
        space: ref.read(writeSpaceProvider),
        value: value,
        stars: stars,
        note: sentNote,
      );
      unawaited(HapticFeedback.selectionClick());
      _savedNote = sentNote ?? '';
      return true;
    } on Object catch (error) {
      _snack(appErrorMessage(l10n, error));
      return false;
    } finally {
      _busy = false;
    }
  }

  Future<bool> _saveNote(Verdict mine) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool saved = await _put(mine.value, stars: mine.stars);
    if (saved) {
      _snack(l10n.cardNoteSaved);
    }
    return saved;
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
      final bool saved = await _saveNote(mine);
      if (!mounted || !saved || _hasUnsavedNote) {
        return;
      }
    }
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _shareProduct(
    Product product,
    Space sourceSpace,
    String? sourceGroupId,
    List<_ShareTarget> targets,
  ) async {
    final AppLocalizations sheetL10n = AppLocalizations.of(context);
    final _ShareTarget? target = await showModalBottomSheet<_ShareTarget>(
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
              for (final _ShareTarget target in targets)
                ListTile(
                  key: ValueKey<String>(
                    target.group == null
                        ? 'shareTargetPersonal'
                        : 'shareTarget_${target.group!.groupId}',
                  ),
                  leading: target.group == null
                      ? const Icon(Icons.lock_outline)
                      : ProfileAvatar(
                          emoji: target.group!.emoji,
                          avatar: target.group!.avatar,
                          size: 36,
                        ),
                  title: Text(
                    target.group?.name ?? l10n.spacePersonal,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => Navigator.of(sheetContext).pop(target),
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
    final String targetName = target.group?.name ?? sheetL10n.spacePersonal;
    try {
      final Verdict? copied = await ref.read(repositoryProvider).shareProduct(
        productRef: product.ref,
        targetSpace: target.space,
        targetGroupId: target.group?.groupId,
        sourceSpace: sourceSpace,
        sourceGroupId: sourceGroupId,
      );
      if (mounted) {
        _snack(
          copied == null
              ? l10n.transferProductCardDone(targetName)
              : l10n.transferProductDone(targetName),
        );
      }
    } on Object catch (error) {
      if (mounted) {
        _snack(l10n.transferProductFailed(appErrorMessage(l10n, error)));
      }
    }
  }

  Future<void> _openEdit(Product product) async {
    if (ref.read(writeSpaceProvider) == Space.group && !ref.read(canWriteGroupProvider)) {
      return;
    }
    final bool? deleted = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext _) => ProductEditScreen(productRef: product.ref),
      ),
    );
    if (deleted == true && mounted && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _delete(Space space, Verdict? previous) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await showConfirmDialog(
      context,
      title: l10n.cardDeleteTitle,
      body: l10n.cardDeleteBody(spaceLabel(l10n, space)),
      confirmLabel: l10n.cardDeleteConfirm,
      confirmColor: verdictColor(VerdictValue.never),
    );
    if (!confirmed || !mounted) {
      return;
    }
    final TasteMemoryRepository repo = ref.read(repositoryProvider);
    final String productRef = widget.productRef;
    await repo.deleteVerdict(productRef: productRef, space: space);
    if (!mounted) {
      return;
    }
    unawaited(HapticFeedback.selectionClick());
    _note.clear();
    _savedNote = '';
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.cardVerdictDeleted),
          action: previous == null
              ? null
              : SnackBarAction(
                  label: l10n.shoppingScanUndo,
                  // Undo may be tapped after the card was popped: restore
                  // through captured repo/product data, not through this State.
                  onPressed: () => unawaited(
                    _restoreVerdict(
                      repo,
                      productRef: productRef,
                      previous: previous,
                      space: space,
                      messenger: messenger,
                      l10n: l10n,
                    ),
                  ),
                ),
        ),
      );
  }

  Future<void> _restoreVerdict(
    TasteMemoryRepository repo, {
    required String productRef,
    required Verdict previous,
    required Space space,
    required ScaffoldMessengerState messenger,
    required AppLocalizations l10n,
  }) async {
    try {
      await repo.putVerdict(
        productRef: productRef,
        space: space,
        value: previous.value,
        stars: previous.stars,
        note: previous.note,
      );
      if (!mounted) {
        return;
      }
      final String note = previous.note ?? '';
      _note.value = TextEditingValue(
        text: note,
        selection: TextSelection.collapsed(offset: note.length),
      );
      _savedNote = note.trim();
      unawaited(HapticFeedback.selectionClick());
    } on Object catch (error) {
      if (mounted) {
        _snack(appErrorMessage(l10n, error));
      } else {
        messenger.showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, error))));
      }
    }
  }

  Future<void> _lock() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool warned = ref.read(settingsProvider).value?[SettingKeys.lockWarned] == '1';
    if (!warned) {
      final bool confirmed = await showConfirmDialog(
        context,
        title: l10n.d2Title,
        body: l10n.d2Body,
        confirmLabel: l10n.d2Confirm,
        icon: Icons.lock_outline,
        bodyStyle: Theme.of(context).textTheme.bodyMedium,
      );
      if (!confirmed || !mounted) {
        return;
      }
    }
    final bool locked = await ref.read(repositoryProvider).lockVerdictToPersonal(productRef: widget.productRef);
    if (locked && mounted) {
      // The group verdict became a tombstone; its old note must not linger in
      // the editor and leak back into the next group verdict.
      _note.clear();
      _savedNote = '';
    }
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
    final bool confirmed = await showConfirmDialog(
      context,
      title: l10n.cardMergeConfirmTitle,
      body: l10n.cardMergeConfirmBody(drop.name, current.name),
      confirmLabel: l10n.cardMergeConfirm,
    );
    if (!confirmed || !mounted) {
      return;
    }
    try {
      await ref.read(repositoryProvider).mergeProducts(keepRef: current.ref, dropRef: drop.ref);
      _snack(l10n.cardMergeDone);
    } on Object catch (error) {
      _snack(appErrorMessage(l10n, error));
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
    final Object? dataError = ref.watch(dataErrorProvider);

    if (data == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.cardTitle)),
        body: DataStateView(
          loading: !ready,
          error: dataError,
          onRetry: () => invalidateCoreData(ref),
          child: Center(child: Text(l10n.cardNotFound)),
        ),
      );
    }

    final Product product = data.product;
    final String? offAttribution = _offAttributionText(l10n, product);
    final Verdict? mine = me == null ? null : data.verdictOf(me.id, space);
    _syncNote(space, mine, ready: me != null);
    final DateTime now = DateTime.now();
    final List<Verdict> familyOpinions = space == Space.group
        ? data.verdicts
              .where((Verdict v) => !v.deleted && v.space == Space.group && v.authorId != me?.id)
              .toList()
        : const <Verdict>[];
    // Share targets: Personal (when the card is opened in a group) plus every
    // writable group except the current one. Archived (left) groups and groups
    // where I am a viewer are never offered (ADR-077).
    final List<_ShareTarget> transferTargets = <_ShareTarget>[
      if (space == Space.group) const _ShareTarget(space: Space.personal),
      for (final GroupManifest g in allGroups)
        if (!(space == Space.group && g.groupId == activeGroupId) &&
            _isWritableGroup(g, me))
          _ShareTarget(space: Space.group, group: g),
    ];
    final bool canTransfer = transferTargets.isNotEmpty;
    final String contextName = activeContextName(context, space, manifest);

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
            onPressed: groupReadOnly
                ? null
                : () => unawaited(
                    addProductToShoppingListFlow(context, ref, productRef: widget.productRef),
                  ),
          ),
          if (!groupReadOnly)
            IconButton(
              tooltip: l10n.productEditTitle,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => unawaited(_openEdit(product)),
            ),
          if ((product.gtin == null && !groupReadOnly) || canTransfer)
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
                if (product.gtin == null && !groupReadOnly)
                  PopupMenuItem<String>(value: 'merge', child: Text(l10n.cardMergeAction)),
                if (canTransfer)
                  PopupMenuItem<String>(value: 'transfer', child: Text(l10n.transferProductAction)),
              ],
            ),
        ],
      ),
      body: ReadableWidth(
        child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (productHasPhoto(product))
                Tooltip(
                  message: l10n.cardPhotoOpen,
                  child: GestureDetector(
                    onTap: () => unawaited(showProductPhotoViewer(context, product)),
                    child: ProductThumb(product: product, size: 72),
                  ),
                )
              else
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
          if (offAttribution != null) ...<Widget>[
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Icon(Icons.info_outline, size: 14, color: theme.colorScheme.outline),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    offAttribution,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (OffEnricher.isFallbackName(product.name) && !groupReadOnly) ...<Widget>[
            const SizedBox(height: 12),
            Card(
              margin: EdgeInsets.zero,
              color: theme.colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 8, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.drive_file_rename_outline,
                          size: 20,
                          color: theme.colorScheme.onSecondaryContainer,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.cardNameMissing,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => unawaited(_openEdit(product)),
                        child: Text(l10n.cardNameMissingAction),
                      ),
                    ),
                  ],
                ),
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
          if (groupReadOnly) ...<Widget>[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppRadii.sm),
              ),
              child: Row(
                children: <Widget>[
                  Icon(Icons.lock_outline, size: 18, color: theme.colorScheme.outline),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      myMember?.removedAt != null
                          ? l10n.groupRemovedNotice
                          : myMember?.leftAt != null
                              ? l10n.groupLeftNotice
                              : l10n.roleViewerNotice,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          _VerdictEditor(
            mine: mine,
            groupReadOnly: groupReadOnly,
            noteController: _note,
            onPut: (VerdictValue value, int? stars) => _put(value, stars: stars),
            onSaveNote: _saveNote,
          ),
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
                  onPressed: groupReadOnly ? null : () => _delete(space, mine),
                  style: TextButton.styleFrom(foregroundColor: verdictColor(VerdictValue.never)),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: Text(l10n.cardDelete),
                ),
              ],
            ),
          ],
          _ProductDetailsCard(product: product),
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
                      style: theme.textTheme.labelMedium,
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
      bottomNavigationBar: widget.fromScanner
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton.icon(
                  onPressed: () => unawaited(_confirmLeave(mine)),
                  icon: const Icon(Icons.qr_code_scanner),
                  label: Text(l10n.cardAddAnother),
                ),
              ),
            )
          : null,
      ),
    );
  }
}

/// One target of the product-card share sheet: Personal or a writable group.
class _ShareTarget {
  const _ShareTarget({required this.space, this.group});

  final Space space;
  final GroupManifest? group;
}

bool _isWritableGroup(GroupManifest group, AuthorProfile? me) {
  final GroupMember? mine = me == null ? null : group.memberById(me.id);
  return mine != null && mine.leftAt == null && mine.role != MemberRole.viewer;
}

bool _hasOffDetails(Product product) {
  return <String?>[
    product.ingredients,
    product.allergens,
    product.quantity,
    product.categories,
    product.manufacturer,
    product.origin,
  ].any((String? value) => value != null && value.trim().isNotEmpty);
}

String? _offAttributionText(AppLocalizations l10n, Product product) {
  final bool hasOffData =
      product.source == ProductSource.off && (product.imageUrl != null || _hasOffDetails(product));
  if (!hasOffData) {
    return null;
  }
  final String? photoPath = product.photoPath;
  final bool hasLocalPhoto =
      photoPath != null && photoPath.isNotEmpty && File(photoPath).existsSync();
  if (product.userEdited) {
    return l10n.cardOffAttributionPartial;
  }
  if (hasLocalPhoto) {
    return l10n.cardOffAttributionNoPhoto;
  }
  return l10n.cardOffAttribution;
}
