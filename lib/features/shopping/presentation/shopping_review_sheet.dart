import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/models.dart';
import '../../../core/providers.dart';
import '../../../core/ui/product_thumb.dart';
import '../../../core/ui/verdict_style.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../core/ui/app_error.dart';

/// S9 stage 3 (ADR-044): post-purchase review shown after "Finish shopping"
/// when at least one item was fully taken. Lets the user set a verdict in the
/// list's space or add the product to the personal "Try" queue.
Future<void> showShoppingReviewSheet(
  BuildContext context,
  WidgetRef ref, {
  required ShoppingList list,
  required List<String> productRefs,
  required bool canWriteVerdict,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (BuildContext _) => _ShoppingReviewSheet(
      list: list,
      productRefs: productRefs,
      canWriteVerdict: canWriteVerdict,
    ),
  );
}

class _ShoppingReviewSheet extends ConsumerWidget {
  const _ShoppingReviewSheet({
    required this.list,
    required this.productRefs,
    required this.canWriteVerdict,
  });

  final ShoppingList list;
  final List<String> productRefs;
  final bool canWriteVerdict;

  Future<void> _putVerdict(
    BuildContext context,
    WidgetRef ref,
    String productRef,
    VerdictValue value,
    Verdict? current,
  ) async {
    if (current?.value == value) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(repositoryProvider).putVerdict(
        productRef: productRef,
        space: list.space,
        groupId: list.space == Space.group ? list.groupId : null,
        value: value,
        stars: current?.stars,
        note: current?.note,
      );
    } on Object catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, error))));
    }
  }

  Future<void> _addTry(
    BuildContext context,
    WidgetRef ref,
    String productRef,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(repositoryProvider).addTryItem(productRef);
    } on Object catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, error))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final List<Product> products = ref.watch(productsProvider).value ?? const <Product>[];
    final Map<String, Product> productsByRef = <String, Product>{
      for (final Product product in products) product.ref: product,
    };
    final String? myId = ref.watch(myProfileProvider)?.id;
    final List<Verdict> verdicts = ref
            .watch(
              shoppingListSpaceVerdictsProvider(
                (space: list.space, groupId: list.groupId),
              ),
            )
            .value ??
        const <Verdict>[];
    final Map<String, Verdict> myVerdicts = <String, Verdict>{
      for (final Verdict verdict in verdicts)
        if (verdict.authorId == myId) verdict.productRef: verdict,
    };
    final Set<String> inTry = <String>{
      for (final TryEntry entry
          in ref.watch(tryItemsProvider).value ?? const <TryEntry>[])
        if (entry.status == TryStatus.pending) entry.productRef,
    };

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.72,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
              child: Text(
                l10n.shoppingReviewTitle,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                l10n.shoppingReviewSubtitle(productRefs.length),
                style: theme.textTheme.bodySmall,
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                itemCount: productRefs.length,
                separatorBuilder: (BuildContext _, int _) => const Divider(height: 1),
                itemBuilder: (BuildContext context, int index) {
                  final String productRef = productRefs[index];
                  final Product? product = productsByRef[productRef];
                  final Verdict? current = myVerdicts[productRef];
                  final bool pendingTry = inTry.contains(productRef);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            if (product != null) ...<Widget>[
                              ProductThumb(product: product, size: 40),
                              const SizedBox(width: 10),
                            ],
                            Expanded(
                              child: Text(
                                product?.name ?? productRef,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: <Widget>[
                            for (final VerdictValue value in VerdictValue.values)
                              _ReviewVerdictButton(
                                key: ValueKey<String>(
                                  'shoppingReviewVerdict-$productRef-${value.name}',
                                ),
                                value: value,
                                selected: current?.value == value,
                                onTap: canWriteVerdict
                                    ? () => _putVerdict(
                                        context,
                                        ref,
                                        productRef,
                                        value,
                                        current,
                                      )
                                    : null,
                              ),
                            OutlinedButton.icon(
                              key: ValueKey<String>('shoppingReviewTry-$productRef'),
                              onPressed: pendingTry
                                  ? null
                                  : () => _addTry(context, ref, productRef),
                              icon: Icon(
                                pendingTry ? Icons.check : Icons.restaurant_menu,
                                size: 16,
                              ),
                              label: Text(
                                pendingTry
                                    ? l10n.shoppingReviewInTry
                                    : l10n.shoppingReviewTryAction,
                              ),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                minimumSize: const Size(0, 36),
                                textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.shoppingReviewDone),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewVerdictButton extends StatelessWidget {
  const _ReviewVerdictButton({
    super.key,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  final VerdictValue value;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
    final Color color = verdictColor(value);
    return FilledButton.icon(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: selected
            ? color
            : color.withValues(alpha: verdictButtonTintAlpha(brightness)),
        foregroundColor: selected
            ? Colors.white
            : verdictButtonForeground(value, brightness),
        side: BorderSide(color: color.withValues(alpha: 0.5)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        minimumSize: const Size(0, 36),
        textStyle: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      icon: Icon(verdictIcon(value), size: 16),
      label: Text(verdictShort(l10n, value)),
    );
  }
}
