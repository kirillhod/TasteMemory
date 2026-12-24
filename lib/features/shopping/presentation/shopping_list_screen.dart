import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/tastememory_repository.dart';
import '../../../core/models/models.dart';
import '../../../core/providers.dart';
import '../../../core/ui/product_thumb.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../shell/home_tab.dart';
import '../../verdict/presentation/product_card_screen.dart';
import 'shopping_actions.dart';

enum _ShoppingFilter { all, toBuy, bought }

enum _ShoppingSort { added, alpha }

/// One personal shopping list: items, quantities, local taken progress,
/// "Start/Finish shopping", bought section and sorting/filtering (S9).
class ShoppingListScreen extends ConsumerStatefulWidget {
  const ShoppingListScreen({super.key, required this.listId});

  final String listId;

  @override
  ConsumerState<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends ConsumerState<ShoppingListScreen> {
  _ShoppingFilter _filter = _ShoppingFilter.all;
  _ShoppingSort _sort = _ShoppingSort.added;

  Future<void> _startShopping(ShoppingList list) async {
    await ref.read(repositoryProvider).setActiveShoppingList(list.id);
    if (!mounted) {
      return;
    }
    ref.read(homeTabProvider.notifier).select(HomeTab.scan);
    Navigator.of(context).maybePop();
  }

  Future<void> _finishShopping() async {
    await ref.read(repositoryProvider).setActiveShoppingList(null);
  }

  Future<void> _toggleBought(ShoppingItem item) async {
    await ref.read(repositoryProvider).setShoppingItemTaken(
      item.id,
      item.isBought ? 0 : item.qtyNeeded,
    );
  }

  Future<void> _clearBought(ShoppingList list, int count) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(l10n.shoppingClearBoughtTitle),
        content: Text(l10n.shoppingClearBoughtBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.shoppingClearBoughtConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    final int removed = await ref.read(repositoryProvider).clearBoughtShoppingItems(list.id);
    if (removed > 0) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.shoppingCleared)));
    }
  }

  Future<void> _openItemEditor(ShoppingItem item, Product? product) async {
    final _ItemEditResult? result = await showModalBottomSheet<_ItemEditResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext _) => _ShoppingItemEditSheet(item: item, product: product),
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

    final List<ShoppingItem> unbought = <ShoppingItem>[];
    final List<ShoppingItem> bought = <ShoppingItem>[];
    for (final ShoppingItem item in items) {
      if (item.isBought) {
        bought.add(item);
      } else {
        unbought.add(item);
      }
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
    final bool showUnbought = _filter != _ShoppingFilter.bought;
    final bool showBought = _filter != _ShoppingFilter.toBuy;
    final int visibleCount =
        (showUnbought ? unbought.length : 0) + (showBought ? bought.length : 0);

    return Scaffold(
      appBar: AppBar(
        title: Text(list.name, overflow: TextOverflow.ellipsis),
        actions: <Widget>[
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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: isActive
                ? _ActiveShoppingCard(
                    list: list,
                    items: items,
                    onFinish: _finishShopping,
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      FilledButton.icon(
                        onPressed: () => _startShopping(list!),
                        icon: const Icon(Icons.shopping_cart_checkout),
                        label: Text(l10n.shoppingStartAction),
                      ),
                      const SizedBox(height: 6),
                      Text(l10n.shoppingStartHint, style: theme.textTheme.bodySmall),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Wrap(
              spacing: 8,
              children: <Widget>[
                ChoiceChip(
                  label: Text(l10n.filterAll),
                  selected: _filter == _ShoppingFilter.all,
                  onSelected: (_) => setState(() => _filter = _ShoppingFilter.all),
                ),
                ChoiceChip(
                  label: Text(l10n.shoppingFilterToBuy),
                  selected: _filter == _ShoppingFilter.toBuy,
                  onSelected: (_) => setState(() => _filter = _ShoppingFilter.toBuy),
                ),
                ChoiceChip(
                  label: Text(l10n.shoppingFilterBought),
                  selected: _filter == _ShoppingFilter.bought,
                  onSelected: (_) => setState(() => _filter = _ShoppingFilter.bought),
                ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? _EmptyList(
                    onAdd: () => showAddShoppingItemSheet(context, ref, listId: widget.listId),
                  )
                : visibleCount == 0
                ? Center(child: Text(l10n.shoppingFilterEmpty))
                : ListView(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 16),
                    children: <Widget>[
                      if (showUnbought && unbought.isNotEmpty) ...<Widget>[
                        _SectionHeader(label: l10n.shoppingToBuySection),
                        for (final ShoppingItem item in unbought)
                          _ShoppingItemTile(
                            item: item,
                            product: productsByRef[item.productRef],
                            onToggle: () => _toggleBought(item),
                            onTap: () => _openItemEditor(item, productsByRef[item.productRef]),
                          ),
                      ],
                      if (showBought && bought.isNotEmpty) ...<Widget>[
                        _SectionHeader(
                          label: l10n.shoppingBoughtSection(bought.length),
                          actionLabel: l10n.shoppingClearBoughtAction,
                          onAction: () => _clearBought(list!, bought.length),
                        ),
                        for (final ShoppingItem item in bought)
                          _ShoppingItemTile(
                            item: item,
                            product: productsByRef[item.productRef],
                            onToggle: () => _toggleBought(item),
                            onTap: () => _openItemEditor(item, productsByRef[item.productRef]),
                          ),
                      ],
                    ],
                  ),
          ),
          if (items.isNotEmpty)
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

class _ActiveShoppingCard extends StatelessWidget {
  const _ActiveShoppingCard({
    required this.list,
    required this.items,
    required this.onFinish,
  });

  final ShoppingList list;
  final List<ShoppingItem> items;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final int total = items.length;
    final int bought = items.where((ShoppingItem item) => item.isBought).length;
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.shopping_cart_checkout, color: theme.colorScheme.onPrimaryContainer),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.shoppingScannerBanner(list.name),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.shoppingProgressLabel(bought, total),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: onFinish,
              icon: const Icon(Icons.done_all),
              label: Text(l10n.shoppingFinishAction),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.label,
    this.actionLabel,
    this.onAction,
  });

  final String label;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 2),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}

class _ShoppingItemTile extends StatelessWidget {
  const _ShoppingItemTile({
    required this.item,
    required this.product,
    required this.onToggle,
    required this.onTap,
  });

  final ShoppingItem item;
  final Product? product;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final bool bought = item.isBought;
    final String unit = shoppingUnitLabel(l10n, item.unit);
    final String subtitle = bought || item.takenQty > 0
        ? '${l10n.shoppingNeedQty(item.qtyNeeded, unit)} · ${l10n.shoppingTakenQty(item.takenQty, item.qtyNeeded)}'
        : l10n.shoppingNeedQty(item.qtyNeeded, unit);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      elevation: 0,
      color: bought ? theme.colorScheme.surfaceContainerHighest : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 8, 4),
          child: Row(
            children: <Widget>[
              Checkbox(
                value: bought,
                onChanged: (_) => onToggle(),
              ),
              if (product != null) ...<Widget>[
                Opacity(
                  opacity: bought ? 0.6 : 1,
                  child: ProductThumb(product: product!, size: 40),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      product?.name ?? item.productRef,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        decoration: bought ? TextDecoration.lineThrough : null,
                        color: bought ? theme.colorScheme.outline : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyList extends StatelessWidget {
  const _EmptyList({required this.onAdd});

  final VoidCallback onAdd;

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
            Text(l10n.shoppingNoItemsBody, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: Text(l10n.shoppingAddItemAction),
            ),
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
  const _ShoppingItemEditSheet({required this.item, required this.product});

  final ShoppingItem item;
  final Product? product;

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
                onMinus: () => _changeQty(-1),
                onPlus: () => _changeQty(1),
              ),
              _StepperRow(
                label: l10n.shoppingTakenLabel,
                value: '$_taken / $_qty',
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
  });

  final String label;
  final String value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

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
          icon: const Icon(Icons.add_circle_outline),
          onPressed: onPlus,
        ),
      ],
    );
  }
}
