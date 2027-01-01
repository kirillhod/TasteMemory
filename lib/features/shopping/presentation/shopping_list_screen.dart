import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/tastememory_repository.dart';
import '../../../core/models/models.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../../../core/ui/data_state_view.dart';
import '../../../core/ui/product_thumb.dart';
import '../../../core/ui/readable_width.dart';
import '../../../core/ui/verdict_style.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../group/widgets/read_only_banner.dart';
import '../../verdict/presentation/product_card_screen.dart';
import 'shopping_actions.dart';
import 'shopping_review_sheet.dart';
import '../../../core/ui/app_error.dart';

enum _ShoppingSort { added, alpha }

/// One personal shopping list: compact reusable list with quick taken +/-,
/// local taken progress, bought bottom section, sorting and start/finish
/// shopping (S9).
class ShoppingListScreen extends ConsumerStatefulWidget {
  const ShoppingListScreen({
    super.key,
    required this.listId,
    this.onBack,
    this.onFinished,
  });

  final String listId;

  /// When embedded in the Lists tab, returns to the list overview instead of
  /// popping a route.
  final VoidCallback? onBack;

  /// Called after a confirmed "finish shopping" reset.
  final VoidCallback? onFinished;

  @override
  ConsumerState<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends ConsumerState<ShoppingListScreen> {
  _ShoppingSort _sort = _ShoppingSort.added;

  Future<void> _startShopping(ShoppingList list) async {
    await ref.read(repositoryProvider).startShoppingList(list.id);
  }

  Future<void> _finishShopping(
    ShoppingList list,
    List<ShoppingItem> bought,
    bool canWrite,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> boughtRefs =
        bought.map((ShoppingItem item) => item.productRef).toList();
    final bool confirmed = await showConfirmDialog(
      context,
      title: l10n.shoppingFinishConfirmTitle,
      body: l10n.shoppingFinishConfirmBody,
      confirmLabel: l10n.shoppingFinishConfirm,
    );
    if (!confirmed || !mounted) {
      return;
    }
    await ref.read(repositoryProvider).finishShoppingList(list.id);
    unawaited(HapticFeedback.mediumImpact());
    if (!mounted) {
      return;
    }
    widget.onFinished?.call();
    if (boughtRefs.isNotEmpty && mounted) {
      await showShoppingReviewSheet(
        context,
        ref,
        list: list,
        productRefs: boughtRefs,
        canWriteVerdict: canWrite,
      );
    }
  }

  Future<void> _changeTaken(ShoppingItem item, int delta) async {
    await ref.read(repositoryProvider).setShoppingItemTaken(
      item.id,
      item.takenQty + delta,
    );
  }

  Future<void> _changeNeeded(ShoppingItem item, int delta) async {
    final int next = item.qtyNeeded + delta;
    if (next < 1) {
      return;
    }
    await ref.read(repositoryProvider).updateShoppingItem(
      id: item.id,
      qtyNeeded: next,
    );
  }

  Future<void> _openItemEditor(
    ShoppingItem item,
    Product? product,
    bool showTaken, {
    required bool canWrite,
    List<GroupMember> members = const <GroupMember>[],
  }) async {
    final _ItemEditResult? result = await showModalBottomSheet<_ItemEditResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext _) => _ShoppingItemEditSheet(
        item: item,
        product: product,
        showTaken: showTaken,
        readOnly: !canWrite,
        members: members,
      ),
    );
    if (result == null || !mounted) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TasteMemoryRepository repo = ref.read(repositoryProvider);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      switch (result.kind) {
        case _ItemEditKind.openProduct:
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (BuildContext _) => ProductCardScreen(productRef: item.productRef),
            ),
          );
        case _ItemEditKind.remove:
          await repo.removeShoppingItem(item.id);
          unawaited(HapticFeedback.selectionClick());
          messenger.showSnackBar(
            SnackBar(
              content: Text(l10n.shoppingItemRemoved),
              action: SnackBarAction(
                label: l10n.shoppingScanUndo,
                onPressed: () => unawaited(_restoreRemovedItem(item, repo, l10n, messenger)),
              ),
            ),
          );
        case _ItemEditKind.save:
          await repo.updateShoppingItem(
            id: item.id,
            qtyNeeded: result.qtyNeeded,
            unit: result.unit,
            assigneeId: result.assigneeId,
          );
          await repo.setShoppingItemTaken(item.id, result.takenQty);
      }
    } on Object catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, error))));
    }
  }

  Future<void> _restoreRemovedItem(
    ShoppingItem item,
    TasteMemoryRepository repo,
    AppLocalizations l10n,
    ScaffoldMessengerState messenger,
  ) async {
    try {
      final ShoppingAddResult added = await repo.addShoppingItem(
        listId: item.listId,
        productRef: item.productRef,
        qtyNeeded: item.qtyNeeded,
        unit: item.unit,
        assigneeId: item.assigneeId,
        note: item.note,
      );
      if (item.takenQty > 0) {
        await repo.setShoppingItemTaken(added.item.id, item.takenQty);
      }
    } on Object catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, error))));
    }
  }

  Widget _wrapBack(Widget screen) {
    final VoidCallback? onBack = widget.onBack;
    if (onBack == null) {
      return screen;
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) {
          onBack();
        }
      },
      child: screen,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final AsyncValue<List<ShoppingList>> listsAsync = ref.watch(allShoppingListsProvider);
    if (firstAsyncError(<AsyncValue<dynamic>>[listsAsync]) != null ||
        isAsyncLoading(<AsyncValue<dynamic>>[listsAsync])) {
      return _wrapBack(
        Scaffold(
          appBar: AppBar(
            leading: widget.onBack == null ? null : BackButton(onPressed: widget.onBack),
            title: Text(l10n.shoppingTitle),
          ),
          body: ReadableWidth(
            child: DataStateView(
              loading: isAsyncLoading(<AsyncValue<dynamic>>[listsAsync]),
              error: firstAsyncError(<AsyncValue<dynamic>>[listsAsync]),
              onRetry: () => ref.invalidate(allShoppingListsProvider),
              child: const SizedBox.shrink(),
            ),
          ),
        ),
      );
    }
    final List<ShoppingList> lists = listsAsync.value ?? const <ShoppingList>[];
    ShoppingList? list;
    for (final ShoppingList candidate in lists) {
      if (candidate.id == widget.listId) {
        list = candidate;
        break;
      }
    }
    if (list == null) {
      return _wrapBack(
        Scaffold(
          appBar: AppBar(
            leading: widget.onBack == null ? null : BackButton(onPressed: widget.onBack),
            title: Text(l10n.shoppingTitle),
          ),
          body: ReadableWidth(
            child: Center(child: Text(l10n.shoppingNoLists)),
          ),
        ),
      );
    }
    final String listGroupId = list.groupId;
    final AsyncValue<List<ShoppingItem>> itemsAsync =
        ref.watch(shoppingListItemsProvider(widget.listId));
    final AsyncValue<List<Product>> productsAsync = ref.watch(productsProvider);
    final List<ShoppingItem> items = itemsAsync.value ?? const <ShoppingItem>[];
    final List<Product> products = productsAsync.value ?? const <Product>[];
    final Map<String, Product> productsByRef = <String, Product>{
      for (final Product product in products) product.ref: product,
    };
    final Set<String> activeIds = ref.watch(activeShoppingListIdsInContextProvider).toSet();
    final bool isActive = activeIds.contains(widget.listId);
    final bool isGroupList = list.space == Space.group;
    // Group list: active members, group manifest and their verdicts for hints.
    final List<GroupManifest> manifests = ref.watch(manifestsProvider);
    GroupManifest? groupManifest;
    if (isGroupList) {
      for (final GroupManifest m in manifests) {
        if (m.groupId == list.groupId) {
          groupManifest = m;
          break;
        }
      }
    }
    final List<GroupMember> groupMembers = groupManifest == null
        ? const <GroupMember>[]
        : groupManifest.members
            .where((GroupMember m) => m.leftAt == null && m.removedAt == null)
            .toList();
    final AsyncValue<List<Verdict>>? groupVerdictsAsync =
        isGroupList ? ref.watch(shoppingListVerdictsProvider(listGroupId)) : null;
    final List<AsyncValue<dynamic>> gateValues = <AsyncValue<dynamic>>[
      itemsAsync,
      productsAsync,
      ?groupVerdictsAsync,
    ];
    final Object? itemsError = firstAsyncError(gateValues);
    final bool itemsLoading = isAsyncLoading(gateValues);
    final List<Verdict> groupVerdicts = groupVerdictsAsync?.value ?? const <Verdict>[];
    final AuthorProfile? me = ref.watch(myProfileProvider);
    final GroupMember? mine = me == null || groupManifest == null
        ? null
        : groupManifest.memberById(me.id);
    // Personal lists are always writable; a group list is writable only for an
    // active editor/owner (viewer and left members are read-only, ADR-077).
    final bool canWrite = !isGroupList ||
        (mine != null && mine.leftAt == null && mine.role != MemberRole.viewer);
    String? assigneeLabel(String? assigneeId) {
      final String? id = assigneeId == null || assigneeId.isEmpty ? null : assigneeId;
      if (id == null) {
        return null;
      }
      for (final GroupMember m in groupMembers) {
        if (m.id == id) {
          return '${m.emoji} ${m.name}';
        }
      }
      return id;
    }

    // Bought grouping only exists during an active trip: outside shopping the
    // list shows its planned quantities and +/- edits qtyNeeded.
    final List<ShoppingItem> unbought = <ShoppingItem>[];
    final List<ShoppingItem> bought = <ShoppingItem>[];
    for (final ShoppingItem item in items) {
      if (isActive && item.isTaken) {
        bought.add(item);
      } else {
        unbought.add(item);
      }
    }
    String plannedLabel(ShoppingItem item) {
      final String? unit = item.unit?.trim();
      return '${item.qtyNeeded} ${unit == null || unit.isEmpty ? l10n.shoppingUnitDefault : unit}';
    }
    int compareItems(ShoppingItem a, ShoppingItem b) {
      if (_sort == _ShoppingSort.alpha) {
        final String na = productsByRef[a.productRef]?.name.toLowerCase() ?? a.productRef;
        final String nb = productsByRef[b.productRef]?.name.toLowerCase() ?? b.productRef;
        final int byName = na.compareTo(nb);
        if (byName != 0) {
          return byName;
        }
      }
      final int byOrder = a.sortOrder.compareTo(b.sortOrder);
      if (byOrder != 0) {
        return byOrder;
      }
      final int byDate = a.createdAt.compareTo(b.createdAt);
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    }

    unbought.sort(compareItems);
    bought.sort(compareItems);

    final Widget screen = Scaffold(
      appBar: AppBar(
        leading: widget.onBack == null ? null : BackButton(onPressed: widget.onBack),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(list.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(
              isActive ? l10n.shoppingStatusActive : l10n.shoppingStatusPlanned,
              style: theme.textTheme.labelSmall?.copyWith(
                color: isActive
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: <Widget>[
          if (!isActive && canWrite)
            IconButton(
              tooltip: l10n.shoppingStartAction,
              icon: const Icon(Icons.shopping_cart_checkout),
              onPressed: () => _startShopping(list!),
            ),
          PopupMenuButton<_ShoppingSort>(
            tooltip: l10n.shoppingSortTooltip,
            icon: const Icon(Icons.sort),
            initialValue: _sort,
            onSelected: (_ShoppingSort value) => setState(() => _sort = value),
            itemBuilder: (BuildContext context) => <PopupMenuEntry<_ShoppingSort>>[
              for (final _ShoppingSort sort in _ShoppingSort.values)
                PopupMenuItem<_ShoppingSort>(
                  value: sort,
                  child: Row(
                    children: <Widget>[
                      if (_sort == sort) const Icon(Icons.check, size: 18),
                      if (_sort == sort) const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          sort == _ShoppingSort.added
                              ? l10n.shoppingSortAdded
                              : l10n.shoppingSortAlpha,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
      body: ReadableWidth(
        child: DataStateView(
          loading: itemsLoading,
          error: itemsError,
          onRetry: () {
            ref.invalidate(shoppingListItemsProvider(widget.listId));
            ref.invalidate(productsProvider);
            if (isGroupList) {
              ref.invalidate(shoppingListVerdictsProvider(listGroupId));
            }
          },
          child: Column(
        children: <Widget>[
          const ReadOnlyBanner(),
          Expanded(
            child: items.isEmpty
                ? _EmptyList(
                    active: isActive,
                    onAdd: isActive || !canWrite
                        ? null
                        : () => showAddShoppingItemSheet(context, ref, listId: widget.listId),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(8, 6, 8, 16),
                    children: <Widget>[
                      for (final ShoppingItem item in unbought)
                        Builder(
                          builder: (BuildContext _) {
                            final String? aLabel = assigneeLabel(item.assigneeId);
                            final Widget? hint = isActive && isGroupList && groupMembers.isNotEmpty
                                ? _GroupOpinionHints(
                                    productRef: item.productRef,
                                    members: groupMembers,
                                    verdicts: groupVerdicts,
                                    assigneeId: item.assigneeId,
                                  )
                                : null;
                            return _ShoppingItemTile(
                              product: productsByRef[item.productRef],
                              fallback: item.productRef,
                              bought: false,
                              counter:
                                  isActive ? '${item.takenQty}/${item.qtyNeeded}' : plannedLabel(item),
                              assigneeLabel: hint == null ? aLabel : null,
                              hint: hint,
                              onMinus: isActive
                                  ? (canWrite && item.takenQty > 0
                                      ? () => _changeTaken(item, -1)
                                      : null)
                                  : (canWrite && item.qtyNeeded > 1
                                      ? () => _changeNeeded(item, -1)
                                      : null),
                              onPlus: isActive
                                  ? (canWrite && item.takenQty < item.qtyNeeded
                                      ? () => _changeTaken(item, 1)
                                      : null)
                                  : (canWrite ? () => _changeNeeded(item, 1) : null),
                              onTap: () => _openItemEditor(
                                item,
                                productsByRef[item.productRef],
                                isActive,
                                canWrite: canWrite,
                                members: isGroupList ? groupMembers : const <GroupMember>[],
                              ),
                            );
                          },
                        ),
                      if (bought.isNotEmpty) ...<Widget>[
                        _SectionHeader(label: l10n.shoppingTakenSection(bought.length)),
                        for (final ShoppingItem item in bought)
                          Builder(
                            builder: (BuildContext _) {
                              final String? aLabel = assigneeLabel(item.assigneeId);
                              final Widget? hint =
                                  isActive && isGroupList && groupMembers.isNotEmpty
                                      ? _GroupOpinionHints(
                                          productRef: item.productRef,
                                          members: groupMembers,
                                          verdicts: groupVerdicts,
                                          assigneeId: item.assigneeId,
                                        )
                                      : null;
                              return _ShoppingItemTile(
                                product: productsByRef[item.productRef],
                                fallback: item.productRef,
                                bought: true,
                                counter: '${item.takenQty}/${item.qtyNeeded}',
                                assigneeLabel: hint == null ? aLabel : null,
                                hint: hint,
                                onMinus: canWrite && item.takenQty > 0
                                    ? () => _changeTaken(item, -1)
                                    : null,
                                onPlus: null,
                                onTap: () => _openItemEditor(
                                  item,
                                  productsByRef[item.productRef],
                                  isActive,
                                  canWrite: canWrite,
                                  members: isGroupList ? groupMembers : const <GroupMember>[],
                                ),
                              );
                            },
                          ),
                      ],
                    ],
                  ),
          ),
          if (isActive && canWrite)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Tooltip(
                        message: l10n.shoppingFinishAction,
                        child: FilledButton.icon(
                          onPressed: () => _finishShopping(list!, bought, canWrite),
                          icon: const Icon(Icons.done_all),
                          label: Text(l10n.shoppingFinishAction),
                        ),
                      ),
                    ),
                    if (canWrite) ...<Widget>[
                      const SizedBox(width: 8),
                      IconButton.outlined(
                        tooltip: l10n.shoppingAddItemAction,
                        icon: const Icon(Icons.add),
                        onPressed: () =>
                            showAddShoppingItemSheet(context, ref, listId: widget.listId),
                      ),
                    ],
                  ],
                ),
              ),
            )
          else if (items.isNotEmpty && canWrite)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        showAddShoppingItemSheet(context, ref, listId: widget.listId),
                    icon: const Icon(Icons.add),
                    label: Text(l10n.shoppingAddItemAction),
                  ),
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
    return _wrapBack(screen);
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 2),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _ShoppingItemTile extends StatelessWidget {
  const _ShoppingItemTile({
    required this.product,
    required this.fallback,
    required this.bought,
    required this.counter,
    required this.onMinus,
    required this.onPlus,
    required this.onTap,
    this.assigneeLabel,
    this.hint,
  });

  final Product? product;
  final String fallback;
  final bool bought;
  final String counter;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;
  final VoidCallback onTap;
  final String? assigneeLabel;
  final Widget? hint;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
      elevation: 0,
      color: bought ? theme.colorScheme.surfaceContainerHighest : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 2, 2, 2),
          child: Row(
            children: <Widget>[
              if (product != null) ...<Widget>[
                Opacity(
                  opacity: bought ? 0.6 : 1,
                  child: ProductThumb(product: product!, size: 38),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      product?.name ?? fallback,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        decoration: bought ? TextDecoration.lineThrough : null,
                        color: bought ? theme.colorScheme.outline : null,
                      ),
                    ),
                    if (assigneeLabel != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Text(
                          l10n.shoppingAssigneeChip(assigneeLabel!),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    if (hint != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: hint!,
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.shoppingDecreaseQty,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.remove_circle_outline, size: 22),
                onPressed: onMinus,
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 40),
                child: Text(
                  counter,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  softWrap: false,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: bought ? theme.colorScheme.outline : theme.colorScheme.onSurface,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.shoppingIncreaseQty,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.add_circle_outline, size: 22),
                onPressed: onPlus,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Group opinions shown while shopping a group list (ADR-035): all active
/// members' verdicts as tiny dots, plus a pinned verdict/warning for the
/// item's "for whom" assignee.
class _GroupOpinionHints extends StatelessWidget {
  const _GroupOpinionHints({
    required this.productRef,
    required this.members,
    required this.verdicts,
    required this.assigneeId,
  });

  final String productRef;
  final List<GroupMember> members;
  final List<Verdict> verdicts;
  final String? assigneeId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final Map<String, Verdict> byAuthor = <String, Verdict>{
      for (final Verdict v in verdicts)
        if (v.productRef == productRef && !v.deleted) v.authorId: v,
    };
    final List<GroupMember> withVotes =
        members.where((GroupMember m) => byAuthor.containsKey(m.id)).toList();
    GroupMember? assignee;
    final String? aid = assigneeId == null || assigneeId!.isEmpty ? null : assigneeId;
    if (aid != null) {
      for (final GroupMember m in members) {
        if (m.id == aid) {
          assignee = m;
          break;
        }
      }
    }
    final Verdict? assigneeVerdict = assignee == null ? null : byAuthor[assignee.id];
    final bool assigneeNever = assigneeVerdict?.value == VerdictValue.never;
    final TextStyle? small = theme.textTheme.labelSmall;

    return Wrap(
      spacing: 8,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        if (assignee != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: assigneeNever
                  ? theme.colorScheme.errorContainer
                  : theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
            child: Text(
              l10n.shoppingAssigneeOpinion(
                assignee.name,
                assigneeVerdict == null
                    ? l10n.shoppingAssigneeNoOpinion
                    : verdictShort(l10n, assigneeVerdict.value),
              ),
              style: small?.copyWith(
                fontWeight: FontWeight.w600,
                color: assigneeNever
                    ? theme.colorScheme.onErrorContainer
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        for (final GroupMember member in withVotes)
          Tooltip(
            message:
                '${member.name}: ${verdictShort(l10n, byAuthor[member.id]!.value)}',
            child: Semantics(
              label:
                  '${member.name}: ${verdictShort(l10n, byAuthor[member.id]!.value)}',
              excludeSemantics: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(member.emoji, style: theme.textTheme.labelSmall),
                  const SizedBox(width: 2),
                  VerdictDot(value: byAuthor[member.id]!.value, size: 11),
                ],
              ),
            ),
          ),
        if (withVotes.isEmpty)
          Text(
            l10n.shoppingNoGroupOpinions,
            style: small?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
      ],
    );
  }
}

class _EmptyList extends StatelessWidget {
  const _EmptyList({required this.active, required this.onAdd});

  final bool active;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.shopping_basket_outlined, size: 56, color: theme.colorScheme.primary),
            const SizedBox(height: 12),
            Text(
              l10n.shoppingNoItemsTitle,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              active ? l10n.shoppingActiveEmptyBody : l10n.shoppingNoItemsBody,
              textAlign: TextAlign.center,
            ),
            if (onAdd != null) ...<Widget>[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: Text(l10n.shoppingAddItemAction),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

enum _ItemEditKind { save, remove, openProduct }

class _ItemEditResult {
  const _ItemEditResult({
    required this.kind,
    this.qtyNeeded = 1,
    this.takenQty = 0,
    this.unit,
    this.assigneeId,
  });

  final _ItemEditKind kind;
  final int qtyNeeded;
  final int takenQty;
  final String? unit;
  final String? assigneeId;
}

class _ShoppingItemEditSheet extends StatefulWidget {
  const _ShoppingItemEditSheet({
    required this.item,
    required this.product,
    required this.showTaken,
    this.readOnly = false,
    this.members = const <GroupMember>[],
  });

  final ShoppingItem item;
  final Product? product;
  final bool showTaken;
  final bool readOnly;
  final List<GroupMember> members;

  @override
  State<_ShoppingItemEditSheet> createState() => _ShoppingItemEditSheetState();
}

class _ShoppingItemEditSheetState extends State<_ShoppingItemEditSheet> {
  late final TextEditingController _unit;
  late int _qty;
  late int _taken;
  late String _assigneeId;

  @override
  void initState() {
    super.initState();
    _unit = TextEditingController(text: widget.item.unit ?? '');
    _qty = widget.item.qtyNeeded;
    _taken = widget.item.takenQty;
    _assigneeId = widget.item.assigneeId ?? '';
  }

  @override
  void dispose() {
    _unit.dispose();
    super.dispose();
  }

  void _changeQty(int delta) {
    final int next = _qty + delta;
    if (next < 1) {
      return;
    }
    setState(() {
      _qty = next;
      if (_taken > _qty) {
        _taken = _qty;
      }
    });
  }

  void _changeTaken(int delta) {
    final int next = _taken + delta;
    if (next < 0 || next > _qty) {
      return;
    }
    setState(() => _taken = next);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final Product? product = widget.product;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                l10n.shoppingEditItemTitle,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  if (product != null) ...<Widget>[
                    ProductThumb(product: product, size: 44),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Text(
                      product?.name ?? widget.item.productRef,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (widget.readOnly) ...<Widget>[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.shoppingQuantityLabel),
                  trailing: Text('${widget.item.qtyNeeded}'),
                ),
                if (widget.showTaken)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.shoppingTakenLabel),
                    trailing: Text('${widget.item.takenQty} / ${widget.item.qtyNeeded}'),
                  ),
                if (widget.item.unit != null && widget.item.unit!.trim().isNotEmpty)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.shoppingUnitLabel),
                    trailing: Text(widget.item.unit!.trim()),
                  ),
              ] else ...<Widget>[
                _StepperRow(
                  label: l10n.shoppingQuantityLabel,
                  value: '$_qty',
                  plusKey: const ValueKey<String>('shoppingEditQtyPlus'),
                  onMinus: () => _changeQty(-1),
                  onPlus: () => _changeQty(1),
                ),
                if (widget.showTaken)
                  _StepperRow(
                    label: l10n.shoppingTakenLabel,
                    value: '$_taken / $_qty',
                    plusKey: const ValueKey<String>('shoppingEditTakenPlus'),
                    onMinus: _taken > 0 ? () => _changeTaken(-1) : null,
                    onPlus: _taken < _qty ? () => _changeTaken(1) : null,
                  ),
                if (widget.members.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 8),
                  Text(
                    l10n.shoppingAssigneeLabel,
                    style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: <Widget>[
                      ChoiceChip(
                        label: Text(l10n.shoppingAssigneeAnyone),
                        selected: _assigneeId.isEmpty,
                        onSelected: (_) => setState(() => _assigneeId = ''),
                      ),
                      for (final GroupMember member in widget.members)
                        ChoiceChip(
                          label: Text('${member.emoji} ${member.name}'),
                          selected: _assigneeId == member.id,
                          onSelected: (_) => setState(() => _assigneeId = member.id),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                TextField(
                  controller: _unit,
                  decoration: InputDecoration(
                    labelText: l10n.shoppingUnitLabel,
                    isDense: true,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.open_in_new),
                title: Text(l10n.shoppingOpenProduct),
                onTap: () => Navigator.of(context).pop(
                  const _ItemEditResult(kind: _ItemEditKind.openProduct),
                ),
              ),
              if (!widget.readOnly) ...<Widget>[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                  title: Text(
                    l10n.shoppingRemoveItem,
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
                  ),
                  onTap: () => Navigator.of(context).pop(
                    const _ItemEditResult(kind: _ItemEditKind.remove),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(l10n.cancel),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.of(context).pop(
                          _ItemEditResult(
                            kind: _ItemEditKind.save,
                            qtyNeeded: _qty,
                            takenQty: _taken,
                            unit: _unit.text.trim(),
                            assigneeId: _assigneeId.isEmpty ? null : _assigneeId,
                          ),
                        ),
                        child: Text(l10n.save),
                      ),
                    ),
                  ],
                ),
              ] else
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.cancel),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.label,
    required this.value,
    required this.onMinus,
    required this.onPlus,
    this.plusKey,
  });

  final String label;
  final String value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;
  final Key? plusKey;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      children: <Widget>[
        Expanded(child: Text(label)),
        IconButton(
          tooltip: l10n.shoppingDecreaseQty,
          icon: const Icon(Icons.remove_circle_outline),
          onPressed: onMinus,
        ),
        SizedBox(
          width: 64,
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        IconButton(
          key: plusKey,
          tooltip: l10n.shoppingIncreaseQty,
          icon: const Icon(Icons.add_circle_outline),
          onPressed: onPlus,
        ),
      ],
    );
  }
}
