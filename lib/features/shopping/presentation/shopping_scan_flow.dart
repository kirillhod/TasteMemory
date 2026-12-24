import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/setting_keys.dart';
import '../../../core/data/tastememory_repository.dart';
import '../../../core/models/models.dart';
import '../../../core/providers.dart';
import '../../../core/ui/product_thumb.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../verdict/presentation/product_card_screen.dart';
import '../domain/shopping_scan.dart';
import 'shopping_actions.dart';

/// S9 shopping-mode scan handler (ADR-035), shared by the scanner and tests.
///
/// * 1 unit remaining → mark taken immediately + Undo snackbar.
/// * More than 1 remaining → confirmation sheet with quantity stepper.
/// * Already fully taken → honest notice, no silent increment.
/// * Not in the active list → sheet: add and take 1 / add only / open card.
Future<void> handleShoppingScanProduct({
  required BuildContext context,
  required WidgetRef ref,
  required String productRef,
}) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final TasteMemoryRepository repo = ref.read(repositoryProvider);
  final String activeId = (await repo.getSetting(SettingKeys.activeShoppingListId)) ?? '';
  if (activeId.isEmpty) {
    return;
  }
  final ShoppingList? list = await repo.shoppingListById(activeId);
  if (list == null) {
    return;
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
          unit: shoppingUnitLabel(l10n, item.unit),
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
      if (!context.mounted) {
        return;
      }
      final _NotInListAction? action = await showModalBottomSheet<_NotInListAction>(
        context: context,
        showDragHandle: true,
        builder: (BuildContext _) => _NotInListSheet(product: product),
      );
      if (action == null || !context.mounted) {
        return;
      }
      if (action == _NotInListAction.openCard) {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext _) => ProductCardScreen(productRef: product.ref),
          ),
        );
        return;
      }
      final ShoppingAddResult added = await repo.addShoppingItem(
        listId: list.id,
        productRef: product.ref,
        qtyNeeded: 1,
        unit: l10n.shoppingUnitDefault,
      );
      if (action == _NotInListAction.addAndTake) {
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
      } else {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(l10n.shoppingAddedToList(list.name))),
          );
      }
  }
}

class _ScanConfirmSheet extends StatefulWidget {
  const _ScanConfirmSheet({
    required this.item,
    required this.product,
    required this.unit,
  });

  final ShoppingItem item;
  final Product product;
  final String unit;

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
                        l10n.shoppingNeedQty(widget.item.qtyNeeded, widget.unit),
                        style: theme.textTheme.bodySmall,
                      ),
                      Text(
                        l10n.shoppingTakenQty(widget.item.takenQty, widget.item.qtyNeeded),
                        style: theme.textTheme.bodySmall,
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
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: _count > 1 ? () => setState(() => _count--) : null,
                ),
                SizedBox(
                  width: 48,
                  child: Text(
                    '$_count',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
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

enum _NotInListAction { addAndTake, addOnly, openCard }

class _NotInListSheet extends StatelessWidget {
  const _NotInListSheet({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.shoppingScanNotInListTitle,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                ProductThumb(product: product, size: 48),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        product.name,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.shoppingScanNotInListBody(product.name),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(_NotInListAction.addAndTake),
              child: Text(l10n.shoppingScanAddAndTake),
            ),
            const SizedBox(height: 6),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(_NotInListAction.addOnly),
              child: Text(l10n.shoppingScanAddOnly),
            ),
            const SizedBox(height: 6),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(_NotInListAction.openCard),
              child: Text(l10n.shoppingOpenProduct),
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
