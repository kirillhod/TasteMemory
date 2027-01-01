import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/files/export_file_name.dart';
import '../../core/files/invite_link.dart';
import '../../core/files/opened_file.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/sync_core/export_format.dart';
import '../../core/ui/window_size.dart';
import '../../core/sync_core/invite.dart';
import '../../l10n/generated/app_localizations.dart';
import '../catalog/presentation/catalog_page.dart';
import '../group/group_page.dart';
import '../group/import_flow.dart';
import '../group/join_group_screen.dart';
import '../scanner/application/scanner_providers.dart';
import '../scanner/presentation/scanner_tab.dart';
import '../shopping/presentation/shopping_lists_page.dart';
import '../try_queue/try_queue_page.dart';
import 'home_tab.dart';

/// Bottom navigation: [Товары] [На пробу③] [Скан] [Списки] [Группа•].
///
/// The Scan tab is the centre slot, equally reachable by left and right thumbs
/// (ADR-066). All five pages live in an [IndexedStack], so widget state
/// survives tab switches. The scanner tab is told whether it is the selected
/// tab: the camera stays off at launch and sleeps after a short grace period
/// once the user leaves the scan tab (ADR-027).
///
/// Adaptive layout: compact widths keep the bottom [NavigationBar]; medium
/// widths (landscape phones, small tablets) use a labelled [NavigationRail]
/// and expanded widths (tablets) use an extended rail (ADR-069).
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  /// Keeps the tab [IndexedStack] (and with it the scanner state/camera) alive
  /// when the adaptive layout switches between the bottom bar and the rail on
  /// rotation (ADR-076).
  final GlobalKey _pagesKey = GlobalKey();
  OpenedFileGateway? _openedFileGateway;
  InviteLinkGateway? _inviteLinkGateway;
  bool _openedFileBusy = false;
  bool _inviteLinkBusy = false;
  bool _openedFilePending = false;
  bool _inviteLinkPending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final OpenedFileGateway gateway = ref.read(openedFileGatewayProvider);
      _openedFileGateway = gateway;
      gateway.setAvailableHandler(_onOpenedFileAvailable);
      unawaited(_consumeOpenedFile());
      final InviteLinkGateway inviteGateway = ref.read(
        inviteLinkGatewayProvider,
      );
      _inviteLinkGateway = inviteGateway;
      inviteGateway.setAvailableHandler(_onInviteLinkAvailable);
      unawaited(_consumeInviteLink());
    });
  }

  @override
  void dispose() {
    _openedFileGateway?.setAvailableHandler(null);
    _inviteLinkGateway?.setAvailableHandler(null);
    super.dispose();
  }

  void _onOpenedFileAvailable() {
    _openedFilePending = true;
    unawaited(_consumeOpenedFile());
  }

  void _onInviteLinkAvailable() {
    _inviteLinkPending = true;
    unawaited(_consumeInviteLink());
  }

  Future<void> _consumeInviteLink() async {
    if (_inviteLinkBusy || !mounted) {
      return;
    }
    _inviteLinkBusy = true;
    try {
      do {
        _inviteLinkPending = false;
        await _handleInviteLinkOnce();
      } while (_inviteLinkPending && mounted);
    } finally {
      _inviteLinkBusy = false;
    }
    if (_inviteLinkPending && mounted) {
      unawaited(_consumeInviteLink());
    }
  }

  Future<void> _handleInviteLinkOnce() async {
    final InviteLinkGateway gateway =
        _inviteLinkGateway ?? ref.read(inviteLinkGatewayProvider);
    final String? raw = await gateway.takeInviteLink();
    if (raw == null || !mounted) {
      return;
    }
    final Invite? invite = Invite.tryParse(raw);
    if (invite == null) {
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => JoinGroupScreen(invite: invite),
      ),
    );
  }

  Future<void> _consumeOpenedFile() async {
    if (_openedFileBusy || !mounted) {
      return;
    }
    _openedFileBusy = true;
    try {
      do {
        _openedFilePending = false;
        await _handleOpenedFileOnce();
      } while (_openedFilePending && mounted);
    } finally {
      _openedFileBusy = false;
    }
    if (_openedFilePending && mounted) {
      unawaited(_consumeOpenedFile());
    }
  }

  Future<void> _handleOpenedFileOnce() async {
    final OpenedFileGateway gateway =
        _openedFileGateway ?? ref.read(openedFileGatewayProvider);
    final OpenedFilePayload payload = await gateway.takeOpenedFile();
    if (!mounted) {
      return;
    }
    switch (payload.status) {
      case OpenedFileStatus.none:
        return;
      case OpenedFileStatus.error:
        final AppLocalizations l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.importPickFailed(payload.error ?? ''))),
        );
        return;
      case OpenedFileStatus.unsupportedName:
        await showImportErrorDialog(
          context,
          const ImportFormatException(ImportProblem.unsupportedFormat),
        );
        return;
      case OpenedFileStatus.ok:
        final Uint8List? bytes = payload.bytes;
        if (bytes == null) {
          return;
        }
        if (isTasteMemoryInviteFileName(payload.name)) {
          final Invite? invite = Invite.tryParse(
            utf8.decode(bytes, allowMalformed: true),
          );
          if (invite == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context).joinQrNotInviteFile),
              ),
            );
            return;
          }
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (BuildContext _) => JoinGroupScreen(invite: invite),
            ),
          );
          return;
        }
        if (!isTasteMemoryExportFileName(payload.name)) {
          await showImportErrorDialog(
            context,
            const ImportFormatException(ImportProblem.unsupportedFormat),
          );
          return;
        }
        await startImportBytesFlow(
          context,
          ref,
          name: payload.name,
          bytes: bytes,
        );
    }
  }

  void _selectTab(int index) {
    final HomeTab next = HomeTab.values[index];
    if (next != HomeTab.scan) {
      ref.read(scannerPurposeProvider.notifier).reset();
    }
    ref.read(homeTabProvider.notifier).select(next);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int tryCount = ref.watch(tryQueueProvider).length;
    final HomeTab tab = ref.watch(homeTabProvider);
    final Object? dataError = ref.watch(dataErrorProvider);
    final AppWindowSize windowSize = AppWindowSize.of(context);
    final bool rail = windowSize.usesRail;

    final Widget pages = IndexedStack(
      key: _pagesKey,
      index: tab.index,
      children: <Widget>[
        const CatalogPage(),
        const TryQueuePage(),
        ScannerTab(active: tab == HomeTab.scan),
        const ShoppingListsPage(),
        const GroupPage(),
      ],
    );

    return Scaffold(
      body: Column(
        children: <Widget>[
          if (dataError != null)
            MaterialBanner(
              leading: Icon(
                Icons.error_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              content: Text(l10n.errorGeneric),
              actions: <Widget>[
                TextButton(
                  onPressed: () => invalidateCoreData(ref),
                  child: Text(l10n.retry),
                ),
              ],
            ),
          Expanded(
            child: rail
                ? Row(
                    children: <Widget>[
                      NavigationRail(
                        selectedIndex: tab.index,
                        onDestinationSelected: _selectTab,
                        extended: windowSize == AppWindowSize.expanded,
                        labelType: windowSize == AppWindowSize.expanded
                            ? null
                            : NavigationRailLabelType.all,
                        scrollable: true,
                        destinations: _railDestinations(l10n, tryCount),
                      ),
                      const VerticalDivider(width: 1, thickness: 1),
                      Expanded(child: pages),
                    ],
                  )
                : pages,
          ),
        ],
      ),
      bottomNavigationBar: rail
          ? null
          : NavigationBar(
              selectedIndex: tab.index,
              onDestinationSelected: _selectTab,
              destinations: <Widget>[
                NavigationDestination(
                  icon: const Icon(Icons.storefront_outlined),
                  selectedIcon: const Icon(Icons.storefront),
                  label: l10n.navProducts,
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
                  icon: _ScanIcon(selected: false),
                  selectedIcon: _ScanIcon(selected: true),
                  label: l10n.navScan,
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

  List<NavigationRailDestination> _railDestinations(
    AppLocalizations l10n,
    int tryCount,
  ) {
    return <NavigationRailDestination>[
      NavigationRailDestination(
        icon: const Icon(Icons.storefront_outlined),
        selectedIcon: const Icon(Icons.storefront),
        label: Text(l10n.navProducts),
      ),
      NavigationRailDestination(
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
        label: Text(l10n.navTry),
      ),
      NavigationRailDestination(
        icon: _ScanIcon(selected: false),
        selectedIcon: _ScanIcon(selected: true),
        label: Text(l10n.navScan),
      ),
      NavigationRailDestination(
        icon: const Icon(Icons.shopping_basket_outlined),
        selectedIcon: const Icon(Icons.shopping_basket),
        label: Text(l10n.navShopping),
      ),
      NavigationRailDestination(
        icon: const Icon(Icons.group_outlined),
        selectedIcon: const Icon(Icons.group),
        label: Text(l10n.navGroup),
      ),
    ];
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
        borderRadius: BorderRadius.circular(AppRadii.pill),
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
