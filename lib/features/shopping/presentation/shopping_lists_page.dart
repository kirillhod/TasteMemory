import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/models.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../../../core/ui/data_state_view.dart';
import '../../../core/ui/readable_width.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../group/widgets/context_switcher.dart';
import '../../group/widgets/read_only_banner.dart';
import 'shopping_actions.dart';
import 'shopping_list_screen.dart';
import '../../../core/ui/app_error.dart';

/// S9 tab: shopping lists of the active context (Personal or the active group,
/// ADR-040). Lists open inside the tab so the bottom navigation stays visible
/// (quick switch to Scan). While a shopping trip is active, the tab shows that
/// list directly instead of the list overview.
class ShoppingListsPage extends ConsumerStatefulWidget {
  const ShoppingListsPage({super.key});

  @override
  ConsumerState<ShoppingListsPage> createState() => _ShoppingListsPageState();
}

class _ShoppingListsPageState extends ConsumerState<ShoppingListsPage> {
  String? _selectedListId;
  bool _browsingWhileActive = false;

  void _openList(ShoppingList list) {
    final bool isActive = ref.read(activeShoppingListIdsInContextProvider).contains(list.id);
    setState(() {
      _selectedListId = list.id;
      _browsingWhileActive = false;
    });
    if (isActive) {
      unawaited(ref.read(repositoryProvider).focusShoppingList(list.id));
    }
  }

  void _backToOverview() {
    setState(() {
      _selectedListId = null;
      _browsingWhileActive = ref.read(activeShoppingListIdsInContextProvider).isNotEmpty;
    });
  }

  void _onListFinished(String listId) {
    setState(() {
      _selectedListId = listId;
      _browsingWhileActive = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<ShoppingList>> listsAsync = ref.watch(shoppingListsProvider);
    final AsyncValue<List<ShoppingList>> allListsAsync = ref.watch(allShoppingListsProvider);
    final AsyncValue<List<ShoppingItem>> itemsAsync = ref.watch(shoppingItemsProvider);
    final Object? dataError = firstAsyncError(<AsyncValue<dynamic>>[
      listsAsync,
      allListsAsync,
      itemsAsync,
    ]);
    final bool dataLoading = isAsyncLoading(<AsyncValue<dynamic>>[
      listsAsync,
      allListsAsync,
      itemsAsync,
    ]);
    if (dataError != null || dataLoading) {
      return Scaffold(
        appBar: AppBar(title: const GroupContextSwitcher()),
        body: ReadableWidth(
          child: DataStateView(
            loading: dataLoading,
            error: dataError,
            onRetry: () {
              ref.invalidate(shoppingListsProvider);
              ref.invalidate(allShoppingListsProvider);
              ref.invalidate(shoppingItemsProvider);
            },
            child: const SizedBox.shrink(),
          ),
        ),
      );
    }
    final List<ShoppingList> lists = listsAsync.value ?? const <ShoppingList>[];
    final ShoppingList? activeList = ref.watch(activeShoppingListProvider);
    final Set<String> activeIds = ref.watch(activeShoppingListIdsInContextProvider).toSet();
    final String? activeId = activeList?.id;
    // With several trips in progress the overview stays visible so any active
    // list can be opened; a single trip still opens straight into its list.
    final bool autoOpenActive =
        activeIds.length == 1 && activeId != null && !_browsingWhileActive;
    final String? shownId = _selectedListId ?? (autoOpenActive ? activeId : null);
    final bool shownExists = shownId != null &&
        (activeList?.id == shownId ||
            lists.any((ShoppingList list) => list.id == shownId));
    if (shownId != null && shownExists) {
      return ShoppingListScreen(
        key: ValueKey<String>('shoppingListScreen-$shownId'),
        listId: shownId,
        onBack: _backToOverview,
        onFinished: () => _onListFinished(shownId),
      );
    }

    final List<ShoppingItem> items = itemsAsync.value ?? const <ShoppingItem>[];
    final Map<String, List<ShoppingItem>> byList = <String, List<ShoppingItem>>{};
    for (final ShoppingItem item in items) {
      (byList[item.listId] ??= <ShoppingItem>[]).add(item);
    }
    final bool groupContext = ref.watch(writeSpaceProvider) == Space.group;
    final bool canWriteGroup = ref.watch(canWriteGroupProvider);
    final bool canCreate = !groupContext || canWriteGroup;

    return Scaffold(
      appBar: AppBar(title: const GroupContextSwitcher()),
      body: ReadableWidth(
        child: Column(
          children: <Widget>[
            const ReadOnlyBanner(),
            Expanded(
              child: lists.isEmpty
                  ? _EmptyShoppingLists(onCreate: canCreate ? _create : null)
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      children: <Widget>[
                        for (final ShoppingList list in lists)
                          _ShoppingListCard(
                            list: list,
                            items: byList[list.id] ?? const <ShoppingItem>[],
                            isActive: activeIds.contains(list.id),
                            canManage: list.space != Space.group || canWriteGroup,
                            onOpen: () => _openList(list),
                            onRename: () => _rename(list),
                            onDelete: () => _delete(list),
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
                      onPressed: canCreate ? _create : null,
                      icon: const Icon(Icons.playlist_add),
                      label: Text(l10n.shoppingCreateAction),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _create() async {
    final ShoppingList? created = await createShoppingListForContext(context, ref);
    if (created == null || !mounted) {
      return;
    }
    _openList(created);
  }

  Future<void> _rename(ShoppingList list) async {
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
      messenger.showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, error))));
    }
  }

  Future<void> _delete(ShoppingList list) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool confirmed = await showConfirmDialog(
      context,
      title: l10n.shoppingDeleteTitle,
      body: list.space == Space.group ? l10n.shoppingDeleteGroupBody : l10n.shoppingDeleteBody,
      confirmLabel: l10n.shoppingDeleteConfirm,
    );
    if (!confirmed) {
      return;
    }
    try {
      await ref.read(repositoryProvider).deleteShoppingList(list.id);
      if (mounted && _selectedListId == list.id) {
        setState(() => _selectedListId = null);
      }
    } on Object catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, error))));
    }
  }
}

class _EmptyShoppingLists extends StatelessWidget {
  const _EmptyShoppingLists({required this.onCreate});

  final VoidCallback? onCreate;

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
            if (onCreate != null) ...<Widget>[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.playlist_add),
                label: Text(l10n.shoppingCreateAction),
              ),
            ],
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
    required this.canManage,
    required this.onOpen,
    required this.onRename,
    required this.onDelete,
  });

  final ShoppingList list;
  final List<ShoppingItem> items;
  final bool isActive;
  final bool canManage;
  final VoidCallback onOpen;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final int total = items.length;
    final int taken = items.where((ShoppingItem item) => item.isTaken).length;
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
            list.space == Space.group
                ? Icons.group_outlined
                : Icons.shopping_basket_outlined,
            color: isActive ? theme.colorScheme.onPrimaryContainer : theme.colorScheme.onSurfaceVariant,
          ),
        ),
        title: Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(list.name, style: theme.textTheme.titleMedium),
            if (list.space == Space.group)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  l10n.spaceGroup,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
            if (isActive)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  l10n.shoppingActiveBadge,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Text(
          total == 0 ? l10n.shoppingNoItemsTitle : l10n.shoppingProgressLabel(taken, total),
        ),
        trailing: !canManage
            ? null
            : PopupMenuButton<_ListMenuAction>(
                tooltip: l10n.shoppingListActionsMenu,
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
