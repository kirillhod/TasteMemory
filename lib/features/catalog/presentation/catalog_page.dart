import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/setting_keys.dart';
import '../../../core/data/tastememory_repository.dart';
import '../../../core/models/models.dart';
import '../../../core/providers.dart';
import '../../../core/ui/app_error.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../../../core/ui/product_thumb.dart';
import '../../../core/ui/readable_width.dart';
import '../../../core/ui/verdict_style.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../group/group_empty_state.dart';
import '../../group/widgets/context_switcher.dart';
import '../../group/widgets/read_only_banner.dart';
import '../../manual/manual_add_screen.dart';
import '../../settings/backup_reminder.dart';
import '../../settings/personal_backup.dart';
import '../../settings/settings_screen.dart';
import '../../shell/home_tab.dart';
import '../../verdict/presentation/product_card_screen.dart';
import '../domain/catalog_view.dart';

/// S1 "Товары" and S5 "Личное": the space switch, search, filters and rows
/// (photo + name + my dot + family aggregate).
class CatalogPage extends ConsumerStatefulWidget {
  const CatalogPage({super.key});

  @override
  ConsumerState<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends ConsumerState<CatalogPage> {
  final TextEditingController _search = TextEditingController();
  bool _manualBusy = false;
  bool _selectionMode = false;
  bool _bulkBusy = false;
  final Set<String> _selected = <String>{};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _dismissFtue() async {
    await ref
        .read(repositoryProvider)
        .setSetting(SettingKeys.ftueFirstProductDismissed, '1');
  }

  void _resetFilters() {
    _search.clear();
    ref.read(catalogQueryProvider.notifier).set('');
    ref.read(catalogFilterProvider.notifier).set(CatalogFilter.all);
  }

  Future<void> _showFilterSheet(
    CatalogFilter current,
    Map<CatalogFilter, int> counts,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final CatalogFilter? selected = await showModalBottomSheet<CatalogFilter>(
      context: context,
      builder: (BuildContext sheetContext) {
        final ThemeData sheetTheme = Theme.of(sheetContext);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                child: Text(
                  l10n.catalogFilterTitle,
                  style: sheetTheme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              for (final CatalogFilter option in CatalogFilter.values)
                ListTile(
                  leading: Icon(
                    option == current
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  title: Text(_filterName(l10n, option)),
                  trailing: Text('${counts[option] ?? 0}'),
                  selected: option == current,
                  onTap: () => Navigator.of(sheetContext).pop(option),
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (selected != null && selected != current) {
      ref.read(catalogFilterProvider.notifier).set(selected);
    }
  }

  Future<void> _showSortSheet(BuildContext context, CatalogSort current) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final CatalogSort? selected = await showModalBottomSheet<CatalogSort>(
      context: context,
      builder: (BuildContext sheetContext) {
        final ThemeData sheetTheme = Theme.of(sheetContext);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                child: Text(
                  l10n.catalogSortTitle,
                  style: sheetTheme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              for (final CatalogSort option in CatalogSort.values)
                ListTile(
                  leading: Icon(
                    option == current
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  title: Text(_sortLabel(l10n, option)),
                  selected: option == current,
                  onTap: () => Navigator.of(sheetContext).pop(option),
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (selected != null && selected != current) {
      await ref.read(repositoryProvider).setSetting(SettingKeys.catalogSort, selected.name);
    }
  }

  bool _canWriteNow() =>
      ref.read(writeSpaceProvider) != Space.group || ref.read(canWriteGroupProvider);

  void _enterSelection({String? ref_}) {
    if (!_canWriteNow()) {
      return;
    }
    setState(() {
      _selectionMode = true;
      if (ref_ != null) {
        _selected.add(ref_);
      }
    });
  }

  void _exitSelection() {
    if (!_selectionMode && _selected.isEmpty) {
      return;
    }
    setState(() {
      _selectionMode = false;
      _selected.clear();
    });
  }

  void _toggleSelected(String ref_) {
    if (!_canWriteNow()) {
      return;
    }
    setState(() {
      _selectionMode = true;
      if (!_selected.remove(ref_)) {
        _selected.add(ref_);
      }
    });
  }

  void _selectAllVisible(List<CatalogRow> rows) {
    setState(() => _selected.addAll(rows.map((CatalogRow row) => row.product.ref)));
  }

  List<String> _selectedExistingRefs() {
    final Set<String> existing = <String>{
      for (final Product product in ref.read(productsProvider).value ?? const <Product>[])
        product.ref,
    };
    return _selected.where(existing.contains).toList(growable: false);
  }

  Future<void> _addManually() async {
    if (_manualBusy) {
      return;
    }
    if (ref.read(writeSpaceProvider) == Space.group &&
        !ref.read(canWriteGroupProvider)) {
      final AppLocalizations l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.unknownReadOnlyNotice)),
      );
      return;
    }
    _manualBusy = true;
    final NavigatorState navigator = Navigator.of(context);
    try {
      final String? productRef = await navigator.push<String?>(
        MaterialPageRoute<String?>(builder: (BuildContext _) => const ManualAddScreen()),
      );
      if (productRef != null && mounted) {
        await navigator.push(
          MaterialPageRoute<void>(
            builder: (BuildContext _) => ProductCardScreen(productRef: productRef),
          ),
        );
      }
    } finally {
      _manualBusy = false;
    }
  }

  Future<void> _runBulk(
    Future<int> Function(TasteMemoryRepository repo) action,
    String Function(int count) done,
  ) async {
    if (_bulkBusy) {
      return;
    }
    setState(() => _bulkBusy = true);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      final int count = await action(ref.read(repositoryProvider));
      if (!mounted) {
        return;
      }
      _exitSelection();
      messenger.showSnackBar(SnackBar(content: Text(done(count))));
    } on Object catch (error) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, error))));
      }
    } finally {
      if (mounted) {
        setState(() => _bulkBusy = false);
      }
    }
  }

  Future<void> _bulkTry() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> refs = _selectedExistingRefs();
    if (refs.isEmpty) {
      return;
    }
    await _runBulk(
      (TasteMemoryRepository repo) => repo.addTryItems(refs),
      (int n) => l10n.catalogBulkTryDone(n),
    );
  }

  Future<void> _bulkDelete() async {
    if (_bulkBusy) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> refs = _selectedExistingRefs();
    if (refs.isEmpty) {
      return;
    }
    final bool confirmed = await showConfirmDialog(
      context,
      title: l10n.catalogBulkDeleteTitle(refs.length),
      body: l10n.catalogBulkDeleteBody,
      confirmLabel: l10n.productDeleteConfirm,
      confirmColor: Theme.of(context).colorScheme.error,
    );
    if (!confirmed || !mounted) {
      return;
    }
    await _runBulk(
      (TasteMemoryRepository repo) => repo.deleteProductsInContext(
        refs,
        space: ref.read(writeSpaceProvider),
        groupId: ref.read(activeVerdictGroupIdProvider),
      ),
      (int n) => l10n.catalogBulkDeleted(n),
    );
  }

  Future<void> _bulkVerdict() async {
    if (_bulkBusy) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> refs = _selectedExistingRefs();
    if (refs.isEmpty) {
      return;
    }
    final VerdictValue? value = await showModalBottomSheet<VerdictValue>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                child: Text(
                  l10n.catalogBulkVerdictTitle,
                  style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              for (final VerdictValue option in VerdictValue.values)
                ListTile(
                  leading: VerdictDot(value: option, size: 14),
                  title: Text(switch (option) {
                    VerdictValue.buy => l10n.verdictBuy,
                    VerdictValue.neutral => l10n.verdictNeutral,
                    VerdictValue.never => l10n.verdictNever,
                  }),
                  onTap: () => Navigator.of(sheetContext).pop(option),
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (value == null || !mounted) {
      return;
    }
    await _runBulk(
      (TasteMemoryRepository repo) => repo.putVerdictsForProducts(
        refs,
        space: ref.read(writeSpaceProvider),
        value: value,
        groupId: ref.read(activeVerdictGroupIdProvider),
      ),
      (int n) => l10n.catalogBulkVerdictDone(n),
    );
  }

  Future<void> _snoozeBackupReminder() async {
    final String until = DateTime.now()
        .toUtc()
        .add(const Duration(days: kBackupSnoozeDays))
        .toIso8601String();
    await ref
        .read(repositoryProvider)
        .setSetting(SettingKeys.backupReminderSnoozedUntil, until);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final Space space = ref.watch(activeSpaceProvider);
    final GroupManifest? manifest = ref.watch(manifestProvider);
    final List<CatalogRow> rows = ref.watch(catalogRowsProvider);
    final bool hasAny = ref.watch(catalogHasAnyRowsProvider);
    final String query = ref.watch(catalogQueryProvider);
    final CatalogFilter filter = ref.watch(catalogFilterProvider);
    final Map<CatalogFilter, int> filterCounts = ref.watch(catalogFilterCountsProvider);
    final CatalogSort sort = ref.watch(catalogSortProvider);
    final bool ready = ref.watch(dataReadyProvider);
    final bool familyWithoutGroup = space == Space.group && manifest == null;
    final BackupReminderStatus backupReminder = ref.watch(backupReminderProvider);
    final bool hasProducts =
        (ref.watch(productsProvider).value ?? const <Product>[]).isNotEmpty;
    final bool ftueDismissed =
        ref.watch(settingsProvider).value?[SettingKeys.ftueFirstProductDismissed] == '1';
    final bool canWrite = ref.watch(writeSpaceProvider) != Space.group ||
        ref.watch(canWriteGroupProvider);
    ref.listen<Space>(activeSpaceProvider, (Space? previous, Space next) {
      if (previous != next) {
        _exitSelection();
      }
    });

    return PopScope(
      canPop: !_selectionMode,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop && _selectionMode) {
          _exitSelection();
        }
      },
      child: Scaffold(
      appBar: _selectionMode
          ? AppBar(
              leading: IconButton(
                tooltip: l10n.catalogSelectionCancel,
                icon: const Icon(Icons.close),
                onPressed: _exitSelection,
              ),
              title: Text(l10n.catalogSelectedCount(_selected.length)),
              actions: <Widget>[
                TextButton(
                  onPressed: rows.isEmpty || _bulkBusy ? null : () => _selectAllVisible(rows),
                  child: Text(l10n.catalogSelectAll),
                ),
              ],
            )
          : AppBar(
              title: const GroupContextSwitcher(),
              actions: <Widget>[
                if (canWrite && ready && rows.isNotEmpty)
                  IconButton(
                    tooltip: l10n.catalogSelectAction,
                    icon: const Icon(Icons.checklist),
                    onPressed: () => _enterSelection(),
                  ),
                IconButton(
                  tooltip: l10n.settingsTitle,
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (BuildContext _) => const SettingsScreen()),
                  ),
                ),
              ],
            ),
      body: ReadableWidth(
        child: Column(
        children: <Widget>[
          const ReadOnlyBanner(),
          if (familyWithoutGroup)
            const Expanded(child: GroupEmptyState())
          else ...<Widget>[
            if (backupReminder.due && hasProducts)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Card(
                  margin: EdgeInsets.zero,
                  color: theme.colorScheme.surfaceContainerHighest,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Icon(
                              Icons.backup_outlined,
                              size: 20,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.backupReminderTitle,
                                style: theme.textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(l10n.backupReminderBody, style: theme.textTheme.bodySmall),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: <Widget>[
                            TextButton(
                              onPressed: _snoozeBackupReminder,
                              child: Text(l10n.backupReminderLater),
                            ),
                            const SizedBox(width: 4),
                            FilledButton.tonal(
                              onPressed: () => backupPersonalFlow(
                                context,
                                ref,
                                withPhotos: true,
                              ),
                              child: Text(l10n.backupReminderAction),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                controller: _search,
                onChanged: (String value) => ref.read(catalogQueryProvider.notifier).set(value),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: l10n.searchHint,
                  isDense: true,
                  suffixIcon: query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: l10n.clear,
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _search.clear();
                            ref.read(catalogQueryProvider.notifier).set('');
                          },
                        ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ActionChip(
                        avatar: _filterAvatar(filter),
                        label: Text(
                          '${_filterName(l10n, filter)} · ${filterCounts[filter] ?? 0}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        tooltip: l10n.catalogFilterTitle,
                        onPressed: () => _showFilterSheet(filter, filterCounts),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.catalogSortTitle,
                    icon: const Icon(Icons.sort),
                    onPressed: () => _showSortSheet(context, sort),
                  ),
                ],
              ),
            ),
            Expanded(
              child: !ready
                  ? const Center(child: CircularProgressIndicator())
                  : rows.isEmpty
                  ? _EmptyCatalog(
                      hasAny: hasAny,
                      onScan: () => ref.read(homeTabProvider.notifier).select(HomeTab.scan),
                      onManualAdd: _addManually,
                      canWrite: canWrite,
                      showFtue: !ftueDismissed && canWrite,
                      onDismissFtue: _dismissFtue,
                      hasActiveQuery: query.isNotEmpty || filter != CatalogFilter.all,
                      onReset: _resetFilters,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(top: 4, bottom: 24),
                      itemCount: rows.length,
                      separatorBuilder: (BuildContext _, int _) =>
                          const Divider(height: 1, indent: 76),
                      itemBuilder: (BuildContext context, int index) {
                        final CatalogRow row = rows[index];
                        final Widget tile = _CatalogTile(
                          row: row,
                          selecting: _selectionMode,
                          selected: _selected.contains(row.product.ref),
                          canDelete: canWrite,
                          onToggle: () => _toggleSelected(row.product.ref),
                          onLongPress: canWrite
                              ? () => _enterSelection(ref_: row.product.ref)
                              : null,
                        );
                        if (_selectionMode || !canWrite) {
                          return tile;
                        }
                        return Dismissible(
                          key: ValueKey<String>('catalog-${row.product.ref}'),
                          direction: DismissDirection.endToStart,
                          background: _DeleteSwipeBackground(label: l10n.productDeleteAction),
                          // The row leaves only after the write succeeded; a
                          // failed delete must not leave a dismissed widget in
                          // the tree.
                          confirmDismiss: (DismissDirection _) async {
                            final ScaffoldMessengerState messenger =
                                ScaffoldMessenger.of(context);
                            if (!await _confirmDeleteProduct(context, l10n)) {
                              return false;
                            }
                            return _deleteProduct(ref, l10n, messenger, row.product.ref);
                          },
                          child: tile,
                        );
                      },
                    ),
            ),
            if (_selectionMode)
              _SelectionBar(
                busy: _bulkBusy,
                canAct: _selected.isNotEmpty,
                onVerdict: _bulkVerdict,
                onTry: _bulkTry,
                onDelete: _bulkDelete,
              ),
          ],
        ],
        ),
      ),
      ),
    );
  }
}

String _filterName(AppLocalizations l10n, CatalogFilter option) {
  return switch (option) {
    CatalogFilter.all => l10n.filterAll,
    CatalogFilter.buy => l10n.filterBuy,
    CatalogFilter.never => l10n.filterNever,
    CatalogFilter.neutral => l10n.filterNeutral,
    CatalogFilter.unrated => l10n.filterUnrated,
  };
}

Widget _filterAvatar(CatalogFilter option) {
  return switch (option) {
    CatalogFilter.all => const Icon(Icons.filter_list, size: 18),
    CatalogFilter.buy => const VerdictDot(value: VerdictValue.buy, size: 12),
    CatalogFilter.never => const VerdictDot(value: VerdictValue.never, size: 12),
    CatalogFilter.neutral => const VerdictDot(value: VerdictValue.neutral, size: 12),
    CatalogFilter.unrated => const Icon(Icons.radio_button_unchecked, size: 16),
  };
}

String _sortLabel(AppLocalizations l10n, CatalogSort sort) {
  return switch (sort) {
    CatalogSort.nameAsc => l10n.catalogSortName,
    CatalogSort.recentlyAdded => l10n.catalogSortNewest,
    CatalogSort.recentlyRated => l10n.catalogSortRated,
    CatalogSort.myStars => l10n.catalogSortStars,
  };
}

Future<bool> _confirmDeleteProduct(BuildContext context, AppLocalizations l10n) {
  return showConfirmDialog(
    context,
    title: l10n.productDeleteTitle,
    body: l10n.productDeleteBody,
    confirmLabel: l10n.productDeleteConfirm,
    confirmColor: Theme.of(context).colorScheme.error,
  );
}

Future<bool> _deleteProduct(
  WidgetRef ref,
  AppLocalizations l10n,
  ScaffoldMessengerState messenger,
  String ref_,
) async {
  final Space space = ref.read(writeSpaceProvider);
  final String? groupId = ref.read(activeVerdictGroupIdProvider);
  try {
    await ref
        .read(repositoryProvider)
        .deleteProductInContext(ref_, space: space, groupId: groupId);
    messenger.showSnackBar(SnackBar(content: Text(l10n.productDeleted)));
    return true;
  } on Object catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, error))));
    return false;
  }
}

class _DeleteSwipeBackground extends StatelessWidget {
  const _DeleteSwipeBackground({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      color: theme.colorScheme.errorContainer,
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.delete_outline, color: theme.colorScheme.onErrorContainer),
          const SizedBox(width: 8),
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onErrorContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _CatalogTile extends ConsumerWidget {
  const _CatalogTile({
    required this.row,
    this.selecting = false,
    this.selected = false,
    this.canDelete = false,
    this.onToggle,
    this.onLongPress,
  });

  final CatalogRow row;
  final bool selecting;
  final bool selected;
  final bool canDelete;
  final VoidCallback? onToggle;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final bool hasFamily = row.familyCounts.values.any((int count) => count > 0);
    final Widget tile = _buildTile(context, l10n, theme, hasFamily);
    if (selecting || !canDelete) {
      return tile;
    }

    return Semantics(
      customSemanticsActions: <CustomSemanticsAction, VoidCallback>{
        CustomSemanticsAction(label: l10n.productDeleteAction): () async {
          final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
          final bool confirmed = await _confirmDeleteProduct(context, l10n);
          if (confirmed) {
            await _deleteProduct(ref, l10n, messenger, row.product.ref);
          }
        },
      },
      child: tile,
    );
  }

  Widget _buildTile(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    bool hasFamily,
  ) {
    return ListTile(
      onTap: selecting
          ? onToggle
          : () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext _) => ProductCardScreen(productRef: row.product.ref),
              ),
            ),
      onLongPress: selecting ? null : onLongPress,
      selected: selecting && selected,
      leading: selecting
          ? Checkbox(value: selected, onChanged: (_) => onToggle?.call())
          : ProductThumb(product: row.product, size: 46),
      title: Text(
        row.product.name,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleMedium?.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: row.product.brand == null || row.product.brand!.isEmpty
          ? null
          : Text(
              row.product.brand!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (hasFamily)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  for (final VerdictValue value in VerdictValue.values)
                    if (row.familyCount(value) > 0)
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Semantics(
                          label: l10n.catalogFamilyCount(
                            verdictShort(l10n, value),
                            row.familyCount(value),
                          ),
                          excludeSemantics: true,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              VerdictDot(value: value, size: 10),
                              const SizedBox(width: 2),
                              Text(
                                '${row.familyCount(value)}',
                                style: theme.textTheme.labelMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                ],
              ),
            ),
          if (row.myValue != null)
            VerdictDot(
              value: row.myValue!,
              size: 16,
              semanticLabel:
                  '${l10n.cardMyVerdict}: ${verdictShort(l10n, row.myValue!)}',
            )
          else
            Semantics(
              label: l10n.cardNoVerdict,
              child: ExcludeSemantics(
                child: Text('—', style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.outline)),
              ),
            ),
        ],
      ),
    );
  }
}

class _SelectionBar extends StatelessWidget {
  const _SelectionBar({
    required this.busy,
    required this.canAct,
    required this.onVerdict,
    required this.onTry,
    required this.onDelete,
  });

  final bool busy;
  final bool canAct;
  final VoidCallback onVerdict;
  final VoidCallback onTry;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool enabled = canAct && !busy;
    final ButtonStyle style = FilledButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      visualDensity: VisualDensity.compact,
    );
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
        child: Row(
          children: <Widget>[
            Expanded(
              child: FilledButton.tonal(
                style: style,
                onPressed: enabled ? onVerdict : null,
                child: Text(l10n.catalogBulkVerdict, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: FilledButton.tonal(
                style: style,
                onPressed: enabled ? onTry : null,
                child: Text(l10n.catalogBulkTry, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: FilledButton.tonal(
                style: style.copyWith(
                  foregroundColor: WidgetStatePropertyAll<Color>(Theme.of(context).colorScheme.error),
                ),
                onPressed: enabled ? onDelete : null,
                child: Text(l10n.catalogBulkDelete, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCatalog extends StatelessWidget {
  const _EmptyCatalog({
    required this.hasAny,
    required this.onScan,
    required this.onManualAdd,
    required this.canWrite,
    required this.showFtue,
    required this.onDismissFtue,
    required this.hasActiveQuery,
    required this.onReset,
  });

  final bool hasAny;
  final VoidCallback onScan;
  final VoidCallback onManualAdd;
  final bool canWrite;
  final bool showFtue;
  final VoidCallback onDismissFtue;
  final bool hasActiveQuery;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    if (hasAny) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(l10n.catalogNoMatches, style: theme.textTheme.bodyLarge),
              if (hasActiveQuery) ...<Widget>[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: onReset,
                  child: Text(l10n.catalogResetAction),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (!showFtue) ...<Widget>[
              Icon(Icons.shopping_basket_outlined, size: 64, color: theme.colorScheme.outline),
              const SizedBox(height: 16),
            ],
            Text(
              l10n.catalogEmptyTitle,
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.catalogEmptyBody,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            if (showFtue) ...<Widget>[
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _FtueStep(icon: Icons.qr_code_scanner, text: l10n.onboardingHowScan),
                      const SizedBox(height: 8),
                      _FtueStep(icon: Icons.touch_app_outlined, text: l10n.onboardingHowVerdict),
                      const SizedBox(height: 8),
                      _FtueStep(icon: Icons.groups_outlined, text: l10n.onboardingHowSee),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            FilledButton.icon(
              onPressed: onScan,
              icon: const Icon(Icons.qr_code_scanner),
              label: Text(l10n.catalogEmptyScan),
            ),
            if (canWrite) ...<Widget>[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: onManualAdd,
                icon: const Icon(Icons.edit_outlined),
                label: Text(l10n.manualTitle),
              ),
            ],
            if (showFtue) ...<Widget>[
              const SizedBox(height: 4),
              TextButton(
                onPressed: onDismissFtue,
                child: Text(l10n.catalogFtueLater),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FtueStep extends StatelessWidget {
  const _FtueStep({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.3),
          ),
        ),
      ],
    );
  }
}
