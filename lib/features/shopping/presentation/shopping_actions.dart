import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/tastememory_repository.dart';
import '../../../core/models/models.dart';
import '../../../core/providers.dart';
import '../../../core/search/product_search.dart';
import '../../../core/ui/product_thumb.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../core/ui/app_error.dart';

/// Prompts for a shopping-list name (create or rename). Returns null on cancel.
Future<String?> showShoppingListNameDialog(
  BuildContext context, {
  required String title,
  required String initialName,
  required String confirmLabel,
}) {
  return showDialog<String>(
    context: context,
    builder: (BuildContext ctx) => _ShoppingListNameDialog(
      title: title,
      initialName: initialName,
      confirmLabel: confirmLabel,
    ),
  );
}

/// Creates a shopping list in the active context (personal or the active group).
Future<ShoppingList?> createShoppingListForContext(
  BuildContext context,
  WidgetRef ref,
) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final String? name = await showShoppingListNameDialog(
    context,
    title: l10n.shoppingCreateTitle,
    initialName: l10n.shoppingNameDefault,
    confirmLabel: l10n.save,
  );
  if (name == null) {
    return null;
  }
  try {
    final Space space = ref.read(writeSpaceProvider);
    final String? groupId = space == Space.group ? ref.read(activeGroupIdProvider) : null;
    return await ref.read(repositoryProvider).createShoppingList(
      name: name,
      space: space,
      groupId: groupId,
    );
  } on Object catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, error))));
    return null;
  }
}

class _ShoppingListNameDialog extends StatefulWidget {
  const _ShoppingListNameDialog({
    required this.title,
    required this.initialName,
    required this.confirmLabel,
  });

  final String title;
  final String initialName;
  final String confirmLabel;

  @override
  State<_ShoppingListNameDialog> createState() => _ShoppingListNameDialogState();
}

class _ShoppingListNameDialogState extends State<_ShoppingListNameDialog> {
  late final TextEditingController _controller;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final String value = _controller.text.trim();
    if (value.isEmpty) {
      setState(() => _error = true);
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(
          labelText: l10n.shoppingNameLabel,
          errorText: _error ? l10n.shoppingNameRequired : null,
        ),
        onChanged: (_) {
          if (_error) {
            setState(() => _error = false);
          }
        },
        onSubmitted: (_) => _submit(),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

/// Product-card action "В список покупок": pick a personal list (or create a
/// new one) and add/increase the product with quantity 1.
Future<void> addProductToShoppingListFlow(
  BuildContext context,
  WidgetRef ref, {
  required String productRef,
}) async {
  if (ref.read(writeSpaceProvider) == Space.group && !ref.read(canWriteGroupProvider)) {
    return;
  }
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final List<ShoppingList> lists =
      ref.read(shoppingListsProvider).value ?? const <ShoppingList>[];

  final String? choice = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (BuildContext sheetContext) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              l10n.shoppingChooseList,
              style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          if (lists.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(l10n.shoppingNoLists),
            ),
          for (final ShoppingList list in lists)
            ListTile(
              leading: Icon(
                list.space == Space.group
                    ? Icons.group_outlined
                    : Icons.shopping_basket_outlined,
              ),
              title: Text(list.name, overflow: TextOverflow.ellipsis),
              onTap: () => Navigator.of(sheetContext).pop(list.id),
            ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.add),
            title: Text(l10n.shoppingNewListAction),
            onTap: () => Navigator.of(sheetContext).pop('__new__'),
          ),
        ],
      ),
    ),
  );
  if (choice == null || !context.mounted) {
    return;
  }

  late String listId;
  String listName = '';
  if (choice == '__new__') {
    final ShoppingList? created = await createShoppingListForContext(context, ref);
    if (created == null) {
      return;
    }
    listId = created.id;
    listName = created.name;
  } else {
    listId = choice;
    for (final ShoppingList list in lists) {
      if (list.id == choice) {
        listName = list.name;
        break;
      }
    }
  }
  try {
    final ShoppingAddResult result = await ref.read(repositoryProvider).addShoppingItem(
      listId: listId,
      productRef: productRef,
      qtyNeeded: 1,
      unit: l10n.shoppingUnitDefault,
    );
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result.created ? l10n.shoppingAddedToList(listName) : l10n.shoppingQuantityIncreased(listName),
        ),
      ),
    );
  } on Object catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, error))));
  }
}

/// Opens the "Add item" sheet: catalog search + create manual product.
Future<void> showAddShoppingItemSheet(
  BuildContext context,
  WidgetRef ref, {
  required String listId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) => _AddShoppingItemSheet(listId: listId),
  );
}

class _AddShoppingItemSheet extends ConsumerStatefulWidget {
  const _AddShoppingItemSheet({required this.listId});

  final String listId;

  @override
  ConsumerState<_AddShoppingItemSheet> createState() => _AddShoppingItemSheetState();
}

class _AddShoppingItemSheetState extends ConsumerState<_AddShoppingItemSheet> {
  final TextEditingController _search = TextEditingController();
  String _query = '';
  bool _busy = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _finishAdd(ShoppingAddResult result, String listName) async {
    if (!mounted) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result.created ? l10n.shoppingAddedToList(listName) : l10n.shoppingQuantityIncreased(listName),
        ),
      ),
    );
  }

  Future<void> _addProduct(Product product) async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    final AppLocalizations l10n = AppLocalizations.of(context);
    try {
      final TasteMemoryRepository repo = ref.read(repositoryProvider);
      final ShoppingAddResult result = await repo.addShoppingItem(
        listId: widget.listId,
        productRef: product.ref,
        qtyNeeded: 1,
        unit: l10n.shoppingUnitDefault,
      );
      final ShoppingList? list = await repo.shoppingListById(widget.listId);
      await _finishAdd(result, list?.name ?? '');
    } on Object catch (error) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, error))));
      }
    }
  }

  Future<void> _addManual(List<Product> products, {String initialName = ''}) async {
    if (_busy) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final _ManualItemInput? input = await showDialog<_ManualItemInput>(
      context: context,
      builder: (BuildContext ctx) => _ManualItemDialog(
        defaultUnit: l10n.shoppingUnitDefault,
        initialName: initialName,
      ),
    );
    if (input == null || !mounted) {
      return;
    }
    setState(() => _busy = true);
    try {
      final TasteMemoryRepository repo = ref.read(repositoryProvider);
      final String normalized = input.name.trim().toLowerCase();
      Product? product;
      for (final Product candidate in products) {
        if (candidate.gtin == null && candidate.name.trim().toLowerCase() == normalized) {
          product = candidate;
          break;
        }
      }
      product ??= await repo.createManualProduct(name: input.name);
      final ShoppingList? list = await repo.shoppingListById(widget.listId);
      final ShoppingAddResult result = await repo.addShoppingItem(
        listId: widget.listId,
        productRef: product.ref,
        qtyNeeded: input.qtyNeeded,
        unit: input.unit,
      );
      if (!mounted) {
        return;
      }
      await _finishAdd(result, list?.name ?? '');
    } on Object catch (error) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, error))));
      }
    }
  }

  List<Product> _searchProducts(List<Product> products, ProductSearchQuery search) {
    int byName(Product a, Product b) => a.name.toLowerCase().compareTo(b.name.toLowerCase());
    if (search.isEmpty) {
      return <Product>[...products]..sort(byName);
    }
    final List<({Product product, int score})> hits = <({Product product, int score})>[];
    for (final Product product in products) {
      final int? score = search.scoreProduct(product);
      if (score != null) {
        hits.add((product: product, score: score));
      }
    }
    hits.sort((({Product product, int score}) a, ({Product product, int score}) b) {
      final int byScore = b.score.compareTo(a.score);
      return byScore != 0 ? byScore : byName(a.product, b.product);
    });
    return <Product>[for (final ({Product product, int score}) hit in hits) hit.product];
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final List<Product> products = ref.watch(productsProvider).value ?? const <Product>[];
    final String queryText = _search.text.trim();
    final ProductSearchQuery search = ProductSearchQuery.parse(_query);
    final List<Product> filtered = _searchProducts(products, search);

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                l10n.shoppingAddTitle,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                controller: _search,
                autofocus: false,
                onChanged: (String value) => setState(() => _query = value),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: l10n.shoppingSearchCatalog,
                  isDense: true,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : () => _addManual(products),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(l10n.shoppingManualAddAction),
                ),
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              products.isEmpty ? l10n.shoppingNoProducts : l10n.shoppingNoMatches,
                              textAlign: TextAlign.center,
                            ),
                            if (queryText.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: _busy
                                    ? null
                                    : () => _addManual(products, initialName: queryText),
                                icon: const Icon(Icons.add),
                                label: Text(l10n.shoppingCreateFromQuery(queryText)),
                              ),
                            ],
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 16),
                      itemCount: filtered.length,
                      itemBuilder: (BuildContext context, int index) {
                        final Product product = filtered[index];
                        return ListTile(
                          leading: ProductThumb(product: product, size: 40),
                          title: Text(product.name, overflow: TextOverflow.ellipsis),
                          subtitle: product.brand == null || product.brand!.isEmpty
                              ? null
                              : Text(product.brand!, overflow: TextOverflow.ellipsis),
                          trailing: const Icon(Icons.add),
                          onTap: _busy ? null : () => _addProduct(product),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ManualItemInput {
  const _ManualItemInput({required this.name, required this.qtyNeeded, required this.unit});

  final String name;
  final int qtyNeeded;
  final String unit;
}

class _ManualItemDialog extends StatefulWidget {
  const _ManualItemDialog({required this.defaultUnit, this.initialName = ''});

  final String defaultUnit;
  final String initialName;

  @override
  State<_ManualItemDialog> createState() => _ManualItemDialogState();
}

class _ManualItemDialogState extends State<_ManualItemDialog> {
  late final TextEditingController _name;
  late final TextEditingController _unit;
  int _qty = 1;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initialName);
    _unit = TextEditingController(text: widget.defaultUnit);
  }

  @override
  void dispose() {
    _name.dispose();
    _unit.dispose();
    super.dispose();
  }

  void _submit() {
    final String name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = true);
      return;
    }
    Navigator.of(context).pop(
      _ManualItemInput(
        name: name,
        qtyNeeded: _qty,
        unit: _unit.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.shoppingManualCreateTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextField(
            controller: _name,
            autofocus: true,
            decoration: InputDecoration(
              labelText: l10n.shoppingManualNameLabel,
              errorText: _error ? l10n.shoppingManualNameRequired : null,
            ),
            onChanged: (_) {
              if (_error) {
                setState(() => _error = false);
              }
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.shoppingQuantityLabel,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              IconButton(
                tooltip: l10n.shoppingDecreaseQty,
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
              ),
              Text('$_qty', style: Theme.of(context).textTheme.titleMedium),
              IconButton(
                tooltip: l10n.shoppingIncreaseQty,
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () => setState(() => _qty++),
              ),
            ],
          ),
          TextField(
            controller: _unit,
            decoration: InputDecoration(labelText: l10n.shoppingUnitLabel),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
