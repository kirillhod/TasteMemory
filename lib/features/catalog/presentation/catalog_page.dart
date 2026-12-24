import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/models.dart';
import '../../../core/providers.dart';
import '../../../core/ui/product_thumb.dart';
import '../../../core/ui/verdict_style.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../group/family_empty_state.dart';
import '../../group/widgets/context_switcher.dart';
import '../../settings/settings_screen.dart';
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

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Space space = ref.watch(activeSpaceProvider);
    final GroupManifest? manifest = ref.watch(manifestProvider);
    final List<CatalogRow> rows = ref.watch(catalogRowsProvider);
    final bool hasAny = ref.watch(catalogHasAnyRowsProvider);
    final String query = ref.watch(catalogQueryProvider);
    final CatalogFilter filter = ref.watch(catalogFilterProvider);
    final bool ready = ref.watch(dataReadyProvider);
    final bool familyWithoutGroup = space == Space.group && manifest == null;

    return Scaffold(
      appBar: AppBar(
        title: const GroupContextSwitcher(),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (BuildContext _) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<Space>(
                segments: <ButtonSegment<Space>>[
                  ButtonSegment<Space>(
                    value: Space.personal,
                    icon: const Icon(Icons.lock_outline, size: 18),
                    label: Text(l10n.spacePersonal),
                  ),
                  ButtonSegment<Space>(
                    value: Space.group,
                    icon: const Icon(Icons.group_outlined, size: 18),
                    label: Text(l10n.spaceGroup),
                  ),
                ],
                selected: <Space>{space},
                onSelectionChanged: (Set<Space> selection) =>
                    ref.read(spaceSelectionProvider.notifier).select(selection.first),
              ),
            ),
          ),
          if (space == Space.personal)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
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
                        l10n.personalBanner,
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
          if (familyWithoutGroup)
            const Expanded(child: FamilyEmptyState())
          else ...<Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                controller: _search,
                onChanged: (String value) => ref.read(catalogQueryProvider.notifier).set(value),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: l10n.searchHint,
                  border: const OutlineInputBorder(),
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
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: <Widget>[
                  for (final CatalogFilter option in CatalogFilter.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: _filterChipLabel(l10n, option),
                        selected: filter == option,
                        onSelected: (_) => ref.read(catalogFilterProvider.notifier).set(option),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: !ready
                  ? const Center(child: CircularProgressIndicator())
                  : rows.isEmpty
                  ? _EmptyCatalog(hasAny: hasAny)
                  : ListView.separated(
                      padding: const EdgeInsets.only(top: 4, bottom: 24),
                      itemCount: rows.length,
                      separatorBuilder: (BuildContext _, int _) =>
                          const Divider(height: 1, indent: 76),
                      itemBuilder: (BuildContext context, int index) =>
                          _CatalogTile(row: rows[index]),
                    ),
            ),
          ],
        ],
      ),
    );
  }
}

Widget _filterChipLabel(AppLocalizations l10n, CatalogFilter option) {
  if (option == CatalogFilter.all) {
    return Text(l10n.filterAll);
  }
  final VerdictValue value = switch (option) {
    CatalogFilter.buy => VerdictValue.buy,
    CatalogFilter.never => VerdictValue.never,
    CatalogFilter.neutral => VerdictValue.neutral,
    CatalogFilter.all => VerdictValue.neutral,
  };
  final String label = switch (option) {
    CatalogFilter.buy => l10n.filterBuy,
    CatalogFilter.never => l10n.filterNever,
    CatalogFilter.neutral => l10n.filterNeutral,
    CatalogFilter.all => l10n.filterAll,
  };
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      VerdictDot(value: value, size: 10),
      const SizedBox(width: 6),
      Text(label),
    ],
  );
}

class _CatalogTile extends StatelessWidget {
  const _CatalogTile({required this.row});

  final CatalogRow row;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool hasFamily = row.familyCounts.values.any((int count) => count > 0);

    return ListTile(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext _) => ProductCardScreen(productRef: row.product.ref),
        ),
      ),
      leading: ProductThumb(product: row.product, size: 46),
      title: Text(row.product.name, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: row.product.brand == null || row.product.brand!.isEmpty
          ? null
          : Text(
              row.product.brand!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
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
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            VerdictDot(value: value, size: 10),
                            const SizedBox(width: 2),
                            Text(
                              '${row.familyCount(value)}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            ),
          if (row.myValue != null)
            VerdictDot(value: row.myValue!, size: 16)
          else
            Text('—', style: TextStyle(fontSize: 16, color: theme.colorScheme.outline)),
        ],
      ),
    );
  }
}

class _EmptyCatalog extends StatelessWidget {
  const _EmptyCatalog({required this.hasAny});

  final bool hasAny;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    if (hasAny) {
      return Center(
        child: Text(l10n.catalogNoMatches, style: theme.textTheme.bodyLarge),
      );
    }
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.shopping_basket_outlined, size: 64, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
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
          ],
        ),
      ),
    );
  }
}
