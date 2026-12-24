import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../l10n/generated/app_localizations.dart';
import '../catalog/presentation/catalog_page.dart';
import '../group/family_page.dart';
import '../scanner/presentation/scanner_tab.dart';
import '../shopping/presentation/shopping_lists_page.dart';
import '../try_queue/try_queue_page.dart';
import 'home_tab.dart';

/// Bottom navigation: [Товары] (● СКАН ●) [На пробу③] [Семья•].
///
/// All four pages live in an [IndexedStack], so widget state survives tab
/// switches. The scanner tab is told whether it is the selected tab: the camera
/// stays off at launch and sleeps after a short grace period once the user
/// leaves the scan tab (ADR-027).
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int tryCount = ref.watch(tryQueueProvider).length;
    final HomeTab tab = ref.watch(homeTabProvider);

    return Scaffold(
      body: IndexedStack(
        index: tab.index,
        children: <Widget>[
          const CatalogPage(),
          ScannerTab(active: tab == HomeTab.scan),
          const TryQueuePage(),
          const ShoppingListsPage(),
          const FamilyPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab.index,
        onDestinationSelected: (int value) =>
            ref.read(homeTabProvider.notifier).select(HomeTab.values[value]),
        destinations: <Widget>[
          NavigationDestination(
            icon: const Icon(Icons.storefront_outlined),
            selectedIcon: const Icon(Icons.storefront),
            label: l10n.navProducts,
          ),
          NavigationDestination(
            icon: _ScanIcon(selected: false),
            selectedIcon: _ScanIcon(selected: true),
            label: l10n.navScan,
          ),
          NavigationDestination(
            icon: Badge.count(
              count: tryCount,
              isLabelVisible: tryCount > 0,
              child: const Icon(Icons.restaurant_menu_outlined),
            ),
            selectedIcon: Badge.count(
              count: tryCount,
              isLabelVisible: tryCount > 0,
              child: const Icon(Icons.restaurant_menu),
            ),
            label: l10n.navTry,
          ),
          NavigationDestination(
            icon: const Icon(Icons.shopping_basket_outlined),
            selectedIcon: const Icon(Icons.shopping_basket),
            label: l10n.navShopping,
          ),
          NavigationDestination(
            icon: const Icon(Icons.group_outlined),
            selectedIcon: const Icon(Icons.group),
            label: l10n.navGroup,
          ),
        ],
      ),
    );
  }
}

class _ScanIcon extends StatelessWidget {
  const _ScanIcon({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      width: 44,
      height: 30,
      decoration: BoxDecoration(
        color: selected ? scheme.primary : scheme.primaryContainer,
        borderRadius: BorderRadius.circular(15),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.qr_code_scanner,
        size: 20,
        color: selected ? scheme.onPrimary : scheme.onPrimaryContainer,
      ),
    );
  }
}
