import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/tastememory_repository.dart';
import '../../../core/models/models.dart';
import '../../../core/providers.dart';
import '../../../core/ui/product_thumb.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../verdict/presentation/product_card_screen.dart';
import 'shopping_actions.dart';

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

  Future<void> _finishShopping(ShoppingList list) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(l10n.shoppingFinishConfirmTitle),
        content: Text(l10n.shoppingFinishConfirmBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.shoppingFinishConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    await ref.read(repositoryProvider).finishShoppingList(list.id);
    if (!mounted) {
      return;
    }
    widget.onFinished?.call();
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

  Future<void> _openItemEditor(ShoppingItem item, Product? product, bool showTaken) async {
    final _ItemEditResult? result = await showModalBottomSheet<_ItemEditResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext _) => _ShoppingItemEditSheet(
        item: item,
        product: product,
        showTaken: showTaken,
      ),
    );
    if (result == null || !mounted) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TasteMemoryRepository repo = ref.read(repositoryProvider);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    switch (result.kind) {
      case _ItemEditKind.openProduct:
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext _) => ProductCardScreen(productRef: item.productRef),
          ),
        );
      case _ItemEditKind.remove:
        await repo.removeShoppingItem(item.id);
        messenger.showSnackBar(SnackBar(content: Text(l10n.shoppingItemRemoved)));
      case _ItemEditKind.save:
        await repo.updateShoppingItem(
          id: item.id,
          qtyNeeded: result.qtyNeeded,
          unit: result.unit,
        );
        await repo.setShoppingItemTaken(item.id, result.takenQty);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final List<ShoppingList> lists = ref.watch(shoppingListsProvider).value ?? const <ShoppingList>[];
    ShoppingList? list;
    for (final ShoppingList candidate in lists) {
      if (candidate.id == widget.listId) {
        list = candidate;
        break;
      }
    }
    if (list == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.shoppingTitle)),
        body: Center(child: Text(l10n.shoppingNoLists)),
      );
    }
    final List<ShoppingItem> items =
        ref.watch(shoppingListItemsProvider(widget.listId)).value ?? const <ShoppingItem>[];
    final List<Product> products = ref.watch(productsProvider).value ?? const <Product>[];
    final Map<String, Product> productsByRef = <String, Product>{
      for (final Product product in products) product.ref: product,
    };
    final String? activeId = ref.watch(activeShoppingListIdProvider);
    final bool isActive = activeId == widget.listId;

    // Bought grouping only exists during an active trip: outside shopping the
    // list shows its planned quantities and +/- edits qtyNeeded.
    final List<ShoppingItem> unbought = <ShoppingItem>[];
    final List<ShoppingItem> bought = <ShoppingItem>[];
    for (final ShoppingItem item in items) {
      if (isActive && item.isBought) {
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

    return Scaffold(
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
          if (isActive)
            IconButton(
              tooltip: l10n.shoppingFinishAction,
              icon: Icon(Icons.done_all, color: theme.colorScheme.primary),
              onPressed: () => _finishShopping(list!),
            )
          else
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
      body: Column(
        children: <Widget>[
          Expanded(
            child: items.isEmpty
                ? _EmptyList(
                    active: isActive,
                    onAdd: isActive
                        ? null
                        : () => showAddShoppingItemSheet(context, ref, listId: widget.listId),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(8, 6, 8, 16),
                    children: <Widget>[
                      for (final ShoppingItem item in unbought)
                        _ShoppingItemTile(
                          product: productsByRef[item.productRef],
                          fallback: item.productRef,
                          bought: false,
                          counter: isActive ? '${item.takenQty}/${item.qtyNeeded}' : plannedLabel(item),
                          onMinus: isActive
                              ? (item.takenQty > 0 ? () => _changeTaken(item, -1) : null)
                              : (item.qtyNeeded > 1 ? () => _changeNeeded(item, -1) : null),
                          onPlus: isActive
                              ? (item.takenQty < item.qtyNeeded ? () => _changeTaken(item, 1) : null)
                              : () => _changeNeeded(item, 1),
                          onTap: () => _openItemEditor(
                            item,
                            productsByRef[item.productRef],
                            isActive,
                          ),
                        ),
                      if (bought.isNotEmpty) ...<Widget>[
                        _SectionHeader(label: l10n.shoppingBoughtSection(bought.length)),
                        for (final ShoppingItem item in bought)
                          _ShoppingItemTile(
                            product: productsByRef[item.productRef],
                            fallback: item.productRef,
                            bought: true,
                            counter: '${item.takenQty}/${item.qtyNeeded}',
                            onMinus: item.takenQty > 0 ? () => _changeTaken(item, -1) : null,
                            onPlus: null,
                            onTap: () => _openItemEditor(
                              item,
                              productsByRef[item.productRef],
                              isActive,
                            ),
                          ),
                      ],
                    ],
                  ),
          ),
          if (!isActive && items.isNotEmpty)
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
    );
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
  });

  final Product? product;
  final String fallback;
  final bool bought;
  final String counter;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
      elevation: 0,
      color: bought ? theme.colorScheme.surfaceContainerHighest : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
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
                child: Text(
                  product?.name ?? fallback,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    decoration: bought ? TextDecoration.lineThrough : null,
                    color: bought ? theme.colorScheme.outline : null,
                  ),
                ),
              ),
              IconButton(
                tooltip: null,
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.remove_circle_outline, size: 22),
                onPressed: onMinus,
              ),
              SizedBox(
                width: 52,
                child: Text(
                  counter,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: bought ? theme.colorScheme.outline : theme.colorScheme.onSurface,
                  ),
                ),
              ),
              IconButton(
                tooltip: null,
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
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

class _EmptyList extends StatelessWidget {
  const _EmptyList({required this.active, required this.onAdd});

  final bool active;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return Center(
      child: Padding(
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
  });

  final _ItemEditKind kind;
  final int qtyNeeded;
  final int takenQty;
  final String? unit;
}

class _ShoppingItemEditSheet extends StatefulWidget {
  const _ShoppingItemEditSheet({
    required this.item,
    required this.product,
    required this.showTaken,
  });

  final ShoppingItem item;
  final Product? product;
  final bool showTaken;

  @override
  State<_ShoppingItemEditSheet> createState() => _ShoppingItemEditSheetState();
}

class _ShoppingItemEditSheetState extends State<_ShoppingItemEditSheet> {
  late final TextEditingController _unit;
  late int _qty;
  late int _taken;

  @override
  void initState() {
    super.initState();
    _unit = TextEditingController(text: widget.item.unit ?? '');
    _qty = widget.item.qtyNeeded;
    _taken = widget.item.takenQty;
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
              const SizedBox(height: 8),
              TextField(
                controller: _unit,
                decoration: InputDecoration(
                  labelText: l10n.shoppingUnitLabel,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.open_in_new),
                title: Text(l10n.shoppingOpenProduct),
                onTap: () => Navigator.of(context).pop(
                  const _ItemEditResult(kind: _ItemEditKind.openProduct),
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                title: Text(
                  l10n.shoppingRemoveItem,
                  style: TextStyle(color: theme.colorScheme.error),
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
                        ),
                      ),
                      child: Text(l10n.save),
                    ),
                  ),
                ],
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
    return Row(
      children: <Widget>[
        Expanded(child: Text(label)),
        IconButton(
          icon: const Icon(Icons.remove_circle_outline),
          onPressed: onMinus,
        ),
        SizedBox(
          width: 64,
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        IconButton(
          key: plusKey,
          icon: const Icon(Icons.add_circle_outline),
          onPressed: onPlus,
        ),
      ],
    );
  }
}
