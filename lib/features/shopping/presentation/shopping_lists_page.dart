import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/models.dart';
import '../../../core/providers.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'shopping_actions.dart';
import 'shopping_list_screen.dart';

/// S9 tab: personal shopping lists (local-only in stage 1).
class ShoppingListsPage extends ConsumerWidget {
  const ShoppingListsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<ShoppingList> lists = ref.watch(shoppingListsProvider).value ?? const <ShoppingList>[];
    final List<ShoppingItem> items = ref.watch(shoppingItemsProvider).value ?? const <ShoppingItem>[];
    final String? activeId = ref.watch(activeShoppingListIdProvider);
    final Map<String, List<ShoppingItem>> byList = <String, List<ShoppingItem>>{};
    for (final ShoppingItem item in items) {
      (byList[item.listId] ??= <ShoppingItem>[]).add(item);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.shoppingTitle)),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: <Widget>[
                  Icon(Icons.lock_outline, size: 18, color: scheme.onSecondaryContainer),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.shoppingPersonalBanner,
                      style: TextStyle(
                        color: scheme.onSecondaryContainer,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: lists.isEmpty
                ? _EmptyShoppingLists(
                    onCreate: () => _create(context, ref),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: <Widget>[
                      for (final ShoppingList list in lists)
                        _ShoppingListCard(
                          list: list,
                          items: byList[list.id] ?? const <ShoppingItem>[],
                          isActive: activeId == list.id,
                          onOpen: () => _open(context, list),
                          onRename: () => _rename(context, ref, list),
                          onDelete: () => _delete(context, ref, list),
                        ),
                    ],
                  ),
          ),
          if (lists.isNotEmpty)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _create(context, ref),
                    icon: const Icon(Icons.playlist_add),
                    label: Text(l10n.shoppingCreateAction),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _open(BuildContext context, ShoppingList list) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => ShoppingListScreen(listId: list.id),
      ),
    );
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final ShoppingList? created = await createPersonalShoppingList(context, ref);
    if (created == null || !context.mounted) {
      return;
    }
    await _open(context, created);
  }

  Future<void> _rename(BuildContext context, WidgetRef ref, ShoppingList list) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String? name = await showShoppingListNameDialog(
      context,
      title: l10n.shoppingRenameTitle,
      initialName: list.name,
      confirmLabel: l10n.save,
    );
    if (name == null) {
      return;
    }
    try {
      await ref.read(repositoryProvider).renameShoppingList(list.id, name);
    } on Object catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, ShoppingList list) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(l10n.shoppingDeleteTitle),
        content: Text(l10n.shoppingDeleteBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.shoppingDeleteConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    try {
      await ref.read(repositoryProvider).deleteShoppingList(list.id);
    } on Object catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }
}

class _EmptyShoppingLists extends StatelessWidget {
  const _EmptyShoppingLists({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.shopping_basket_outlined, size: 64, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              l10n.shoppingEmptyTitle,
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.shoppingEmptyBody,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.playlist_add),
              label: Text(l10n.shoppingCreateAction),
            ),
          ],
        ),
      ),
    );
  }
}

enum _ListMenuAction { rename, delete }

class _ShoppingListCard extends StatelessWidget {
  const _ShoppingListCard({
    required this.list,
    required this.items,
    required this.isActive,
    required this.onOpen,
    required this.onRename,
    required this.onDelete,
  });

  final ShoppingList list;
  final List<ShoppingItem> items;
  final bool isActive;
  final VoidCallback onOpen;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final int total = items.length;
    final int bought = items.where((ShoppingItem item) => item.isBought).length;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onOpen,
        contentPadding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
        leading: CircleAvatar(
          backgroundColor: isActive
              ? theme.colorScheme.primaryContainer
              : theme.colorScheme.surfaceContainerHighest,
          child: Icon(
            Icons.shopping_basket_outlined,
            color: isActive ? theme.colorScheme.onPrimaryContainer : theme.colorScheme.onSurfaceVariant,
          ),
        ),
        title: Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(list.name, style: theme.textTheme.titleMedium),
            if (isActive)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  l10n.shoppingActiveBadge,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Text(
          total == 0 ? l10n.shoppingNoItemsTitle : l10n.shoppingProgressLabel(bought, total),
        ),
        trailing: PopupMenuButton<_ListMenuAction>(
          onSelected: (_ListMenuAction action) {
            switch (action) {
              case _ListMenuAction.rename:
                onRename();
              case _ListMenuAction.delete:
                onDelete();
            }
          },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<_ListMenuAction>>[
            PopupMenuItem<_ListMenuAction>(
              value: _ListMenuAction.rename,
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.edit_outlined),
                title: Text(l10n.shoppingRenameAction),
              ),
            ),
            PopupMenuItem<_ListMenuAction>(
              value: _ListMenuAction.delete,
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.delete_outline),
                title: Text(l10n.shoppingDeleteAction),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
