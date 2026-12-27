import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/setting_keys.dart';
import '../../../core/data/tastememory_repository.dart';
import '../../../core/models/models.dart';
import '../../../core/providers.dart';
import '../../../core/ui/product_thumb.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/shopping_scan.dart';

/// S9 shopping-mode scan handler (ADR-035), shared by the scanner and tests.
///
/// * 1 unit remaining → mark taken immediately + Undo snackbar.
/// * More than 1 remaining → confirmation sheet with quantity stepper.
/// * Already fully taken → honest notice, no silent increment.
/// * Not in the active list → add with needed 1, mark taken + Undo snackbar
///   (Undo removes the newly added line).
Future<void> handleShoppingScanProduct({
  required BuildContext context,
  required WidgetRef ref,
  required String productRef,
}) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final TasteMemoryRepository repo = ref.read(repositoryProvider);
  final Space space = ref.read(writeSpaceProvider);
  final String? groupId = ref.read(activeVerdictGroupIdProvider);
  if (space == Space.group && !ref.read(canWriteGroupProvider)) {
    return;
  }
  // Only active trips of the current space/group are valid targets; an active
  // list of another group must never receive a scan made in this context.
  final List<String> activeIds = await repo.activeShoppingListIds();
  final List<ShoppingList> contextLists = <ShoppingList>[];
  for (final String id in activeIds) {
    final ShoppingList? candidate = await repo.shoppingListById(id);
    if (candidate == null) {
      continue;
    }
    if (candidate.space != space) {
      continue;
    }
    if (space == Space.group && candidate.groupId != groupId) {
      continue;
    }
    contextLists.add(candidate);
  }
  if (contextLists.isEmpty) {
    return;
  }
  // Explicit target wins (ADR-076): the list chosen in the scanner (or the
  // latest active trip of this context) is used even if the product is already
  // planned in another active list of the same context.
  final String preferred = (await repo.getSetting(SettingKeys.activeShoppingListId)) ?? '';
  ShoppingList list = contextLists.last;
  for (final ShoppingList candidate in contextLists) {
    if (candidate.id == preferred) {
      list = candidate;
      break;
    }
  }
  final Product? product = await repo.productByRef(productRef);
  if (product == null) {
    return;
  }
  final ShoppingItem? item = await repo.shoppingItemForProduct(list.id, productRef);
  final ShoppingScanDecision decision = shoppingScanDecision(item);
  switch (decision) {
    case ShoppingScanDecision.alreadyTaken:
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.shoppingScanAlreadyTaken(product.name))),
        );
    case ShoppingScanDecision.autoTakeLast:
      final int previous = item!.takenQty;
      await repo.setShoppingItemTaken(item.id, item.qtyNeeded);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.shoppingScanTakenNow(product.name)),
            action: SnackBarAction(
              label: l10n.shoppingScanUndo,
              onPressed: () => unawaited(repo.setShoppingItemTaken(item.id, previous)),
            ),
          ),
        );
    case ShoppingScanDecision.confirmPartial:
      if (!context.mounted) {
        return;
      }
      final int? count = await showModalBottomSheet<int>(
        context: context,
        showDragHandle: true,
        builder: (BuildContext _) => _ScanConfirmSheet(
          item: item!,
          product: product,
        ),
      );
      if (count == null || count <= 0) {
        return;
      }
      final ShoppingItem current = item!;
      final int previous = current.takenQty;
      await repo.setShoppingItemTaken(current.id, previous + count);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.shoppingScanTakenNow(product.name)),
            action: SnackBarAction(
              label: l10n.shoppingScanUndo,
              onPressed: () => unawaited(repo.setShoppingItemTaken(current.id, previous)),
            ),
          ),
        );
    case ShoppingScanDecision.notInList:
      final ShoppingAddResult added = await repo.addShoppingItem(
        listId: list.id,
        productRef: product.ref,
        qtyNeeded: 1,
        unit: l10n.shoppingUnitDefault,
      );
      await repo.setShoppingItemTaken(added.item.id, 1);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.shoppingScanTakenNow(product.name)),
            action: SnackBarAction(
              label: l10n.shoppingScanUndo,
              onPressed: () => unawaited(repo.removeShoppingItem(added.item.id)),
            ),
          ),
        );
  }
}

class _ScanConfirmSheet extends StatefulWidget {
  const _ScanConfirmSheet({
    required this.item,
    required this.product,
  });

  final ShoppingItem item;
  final Product product;

  @override
  State<_ScanConfirmSheet> createState() => _ScanConfirmSheetState();
}

class _ScanConfirmSheetState extends State<_ScanConfirmSheet> {
  int _count = 1;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final int remaining = widget.item.remaining;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.shoppingScanSheetTitle,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                ProductThumb(product: widget.product, size: 48),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        widget.product.name,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${widget.item.takenQty}/${widget.item.qtyNeeded}',
                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.shoppingQuantityLabel,
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
                IconButton(
                  tooltip: l10n.shoppingDecreaseQty,
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: _count > 1 ? () => setState(() => _count--) : null,
                ),
                SizedBox(
                  width: 48,
                  child: Text(
                    '$_count',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  tooltip: l10n.shoppingIncreaseQty,
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: _count < remaining ? () => setState(() => _count++) : null,
                ),
              ],
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(_count),
              icon: const Icon(Icons.check),
              label: Text(l10n.shoppingScanTakeCount(_count)),
            ),
            const SizedBox(height: 6),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(remaining),
              child: Text(l10n.shoppingScanTakeAll(remaining)),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ),
    );
  }
}

