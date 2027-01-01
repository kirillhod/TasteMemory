import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/barcode/code_resolver.dart';
import '../../../core/data/tastememory_repository.dart';
import '../../../core/models/models.dart';
import '../../../core/providers.dart';
import '../../../core/sync_core/invite.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../group/join_group_screen.dart';
import '../../group/widgets/context_switcher.dart';
import '../../manual/manual_add_screen.dart';
import '../../shopping/presentation/shopping_scan_flow.dart';
import '../../../core/ui/route_observer.dart';
import '../../verdict/presentation/product_card_screen.dart';
import '../application/scanner_providers.dart';
import '../domain/scan_code.dart';
import '../domain/scan_debounce.dart';
import '../domain/scan_formats.dart';
import '../domain/scanner_frame.dart';
import '../domain/scanner_wake_policy.dart';
import 'scanner_colors.dart';
import 'unknown_product_screen.dart';
import 'widgets/manual_code_dialog.dart';

import 'widgets/scanner_overlay.dart';

/// S2 scanner, living permanently in the shell's IndexedStack.
///
/// The camera is off at launch and wakes only when [active] becomes true.
/// After leaving the scan tab it stays warm for [idleGrace] and then sleeps
/// (ADR-027); backgrounding the app sleeps immediately.
///
/// Decoded codes are resolved locally: product GTIN/weight codes open the
/// product card (or the quick-add screen for unknown goods), group invite QRs
/// never open a product card, and anything else gets an honest message.
class ScannerTab extends ConsumerStatefulWidget {
  const ScannerTab({
    super.key,
    required this.active,
    this.idleGrace = kScannerWakeGrace,
  });

  /// Whether the scanner tab is currently selected in the shell.
  final bool active;

  /// Time the camera stays warm after the tab becomes inactive.
  final Duration idleGrace;

  @override
  ConsumerState<ScannerTab> createState() => _ScannerTabState();
}

class _ScannerTabState extends ConsumerState<ScannerTab>
    with WidgetsBindingObserver, RouteAware {
  final ScanDebouncer _debouncer = ScanDebouncer();
  late final MobileScannerController _controller;
  late final ScannerWakePolicy _wakePolicy;
  ModalRoute<void>? _route;
  bool _routeVisible = true;
  bool _busy = false;
  String? _lastUnknownValue;
  DateTime? _lastUnknownAt;
  Offset? _focusTap;
  Timer? _focusTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = ref.read(scannerControllerProvider);
    _wakePolicy = ScannerWakePolicy(
      grace: widget.idleGrace,
      onWake: () => unawaited(_startCamera()),
      onSleep: () => unawaited(_stopCamera()),
    );
    final AppLifecycleState? lifecycle = WidgetsBinding.instance.lifecycleState;
    _wakePolicy.setBackgrounded(lifecycle != null && lifecycle != AppLifecycleState.resumed);
    _wakePolicy.setActive(widget.active);
  }

  @override
  void didUpdateWidget(covariant ScannerTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
      _wakePolicy.setActive(widget.active);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ModalRoute<void>? route = ModalRoute.of(context);
    if (route != _route) {
      if (_route != null) {
        appRouteObserver.unsubscribe(this);
      }
      _route = route;
      if (route != null) {
        appRouteObserver.subscribe(this, route);
      }
    }
    _setRouteVisible(route?.isCurrent ?? true);
  }

  void _setRouteVisible(bool visible) {
    if (_routeVisible == visible) {
      return;
    }
    _routeVisible = visible;
    _wakePolicy.setRouteCovered(!visible);
  }

  @override
  void didPushNext() => _setRouteVisible(false);

  @override
  void didPopNext() => _setRouteVisible(true);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _wakePolicy.setBackgrounded(state != AppLifecycleState.resumed);
  }

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    _focusTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _wakePolicy.dispose();
    unawaited(_stopCamera());
    super.dispose();
  }

  void _handleFocusTap(TapDownDetails details, Size widgetSize) {
    if (!widget.active) {
      return;
    }
    final MobileScannerState state = _controller.value;
    final Offset point = focusPointForTap(
      localPosition: details.localPosition,
      widgetSize: widgetSize,
      textureSize: state.size,
      orientation: state.deviceOrientation,
    );
    unawaited(_controller.setFocusPoint(point).catchError((Object _) {}));
    _focusTimer?.cancel();
    setState(() => _focusTap = details.localPosition);
    _focusTimer = Timer(const Duration(milliseconds: 750), () {
      if (mounted) {
        setState(() => _focusTap = null);
      }
    });
  }

  Future<void> _startCamera() async {
    if (_controller.value.isRunning || _controller.value.isStarting) {
      return;
    }
    // Returning from the system permission dialog resumes the app; retrying
    // start() here would immediately request permission again and loop. Only
    // the explicit Retry button restarts after a permission denial.
    if (_controller.value.error?.errorCode ==
        MobileScannerErrorCode.permissionDenied) {
      return;
    }
    try {
      await _controller.start();
    } on Object {
      // Errors are rendered from controller.value.error via errorBuilder.
    }
  }

  Future<void> _stopCamera() async {
    try {
      await _controller.stop();
    } on Object {
      // Camera already stopped or controller disposed.
    }
  }

  void _onDetect(BarcodeCapture capture) {
    if (!widget.active || _busy) {
      return;
    }
    final ModalRoute<dynamic>? route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) {
      // A product card, dialog or another route is above the shell.
      return;
    }
    final ScannedCode? code = pickScannedCode(capture.barcodes, DateTime.now());
    if (code == null) {
      return;
    }
    // S2: the same code within 2 seconds produces one card, not a stack of them.
    if (!_debouncer.accept(code)) {
      return;
    }
    unawaited(HapticFeedback.mediumImpact());
    final ResolvedCode resolved = resolveBarcode(rawValue: code.value, format: code.format);
    if (resolved is UnknownCode &&
        ref.read(scannerPurposeProvider) != ScannerPurpose.invite) {
      _showUnknown(resolved);
      return;
    }
    unawaited(_handleResolution(resolved));
  }

  void _showUnknown(UnknownCode unknown) {
    final DateTime now = DateTime.now();
    if (_lastUnknownValue == unknown.rawValue &&
        _lastUnknownAt != null &&
        now.difference(_lastUnknownAt!) < const Duration(seconds: 5)) {
      return;
    }
    _lastUnknownValue = unknown.rawValue;
    _lastUnknownAt = now;
    final AppLocalizations l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.scanUnknownBody(unknown.rawValue)),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  void _showTransient(String text) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), duration: const Duration(seconds: 3)),
      );
  }

  Future<void> _handleResolution(ResolvedCode resolved) async {
    if (_busy || !mounted) {
      return;
    }
    if (ref.read(scannerPurposeProvider) == ScannerPurpose.invite &&
        resolved is! InviteQrCode) {
      _showTransient(AppLocalizations.of(context).scanNotInvite);
      return;
    }
    switch (resolved) {
      case InviteQrCode(:final Invite invite):
        _busy = true;
        try {
          await _showInvite(invite);
        } finally {
          _busy = false;
        }
      case ProductCode():
        await _openProductCode(resolved);
      case UnknownCode():
        _showUnknown(resolved);
    }
  }

  Future<void> _showInvite(Invite invite) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String groupName = invite.groupName.trim().isEmpty
        ? l10n.createGroupNameDefault
        : invite.groupName;
    final bool join = await showConfirmDialog(
      context,
      title: l10n.scanInviteTitle,
      body: l10n.scanInviteBody(groupName),
      confirmLabel: l10n.joinInviteConfirm,
      icon: Icons.family_restroom_outlined,
    );
    if (join && mounted) {
      if (ref.read(scannerPurposeProvider) == ScannerPurpose.invite) {
        ref.read(scannerPurposeProvider.notifier).reset();
      }
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (BuildContext _) => JoinGroupScreen(invite: invite)),
      );
    }
  }

  Future<void> _pickFromGallery() async {
    if (_busy) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    _busy = true;
    String? path;
    List<ScannedCode> codes = const <ScannedCode>[];
    try {
      path = await ref.read(galleryImagePickerProvider).pickFromGallery();
      if (path != null) {
        codes = await ref.read(imageCodeDecoderProvider).decodeImage(path);
      }
    } on Object {
      _busy = false;
      _showTransient(l10n.scanImageFailed);
      return;
    }
    _busy = false;
    if (!mounted || path == null) {
      return;
    }
    if (codes.isEmpty) {
      _showTransient(l10n.scanImageNoCode);
      return;
    }
    final bool inviteMode = ref.read(scannerPurposeProvider) == ScannerPurpose.invite;
    if (inviteMode) {
      for (final ScannedCode code in codes) {
        final ResolvedCode resolved = resolveBarcode(
          rawValue: code.value,
          format: code.format,
        );
        if (resolved is InviteQrCode) {
          await _showInvite(resolved.invite);
          return;
        }
      }
      _showTransient(l10n.joinQrNoInvite);
      return;
    }
    final ScannedCode first = codes.first;
    await _handleResolution(resolveBarcode(rawValue: first.value, format: first.format));
  }

  void _cancelInviteMode() {
    ref.read(scannerPurposeProvider.notifier).reset();
  }

  Future<void> _openShoppingListSheet() async {
    final TasteMemoryRepository repo = ref.read(repositoryProvider);
    final String? selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) => Consumer(
        builder: (BuildContext context, WidgetRef ref, Widget? _) {
          final AppLocalizations l10n = AppLocalizations.of(context);
          final ThemeData theme = Theme.of(context);
          final List<ShoppingList> lists = ref.watch(activeShoppingListsProvider);
          final String? current = ref.watch(activeShoppingListIdProvider);
          return SafeArea(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    l10n.shoppingScanPickListTitle,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                for (final ShoppingList list in lists)
                  ListTile(
                    key: ValueKey<String>('scannerList_${list.id}'),
                    leading: Icon(
                      Icons.shopping_cart_checkout,
                      color: list.id == current ? theme.colorScheme.primary : null,
                    ),
                    title: Text(list.name, overflow: TextOverflow.ellipsis),
                    selected: list.id == current,
                    trailing: list.id == current ? const Icon(Icons.check) : null,
                    onTap: () => Navigator.of(context).pop(list.id),
                  ),
              ],
            ),
          );
        },
      ),
    );
    if (selected == null || !mounted) {
      return;
    }
    await repo.focusShoppingList(selected);
  }

  Future<void> _openProductCode(ProductCode code) async {
    _busy = true;
    try {
      final String? productRef = await ref.read(repositoryProvider).lookupProductRef(code.lookupKey);
      if (!mounted) {
        return;
      }
      if (productRef == null) {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext _) => UnknownProductScreen(code: code),
          ),
        );
      } else if (ref.read(activeShoppingListProvider) != null) {
        await handleShoppingScanProduct(
          context: context,
          ref: ref,
          productRef: productRef,
        );
      } else {
        await _openCard(productRef);
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> _openCard(String productRef) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => ProductCardScreen(
          productRef: productRef,
          fromScanner: true,
        ),
      ),
    );
  }

  Future<void> _enterCode() async {
    if (_busy) {
      return;
    }
    final ManualCodeEntry? entry = await showManualCodeDialog(context);
    if (entry == null || !mounted) {
      return;
    }
    // Manual entry bypasses the camera debounce (it is an explicit action).
    // Resolve the typed digits (not the padded GTIN-14) so an EAN-13 prefix-2
    // weight code gets the same WeightProductCode key as a camera scan.
    await _handleResolution(resolveBarcode(rawValue: entry.raw, format: null));
  }

  Future<void> _addManually() async {
    if (_busy) {
      return;
    }
    if (ref.read(writeSpaceProvider) == Space.group && !ref.read(canWriteGroupProvider)) {
      final AppLocalizations l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.unknownReadOnlyNotice)),
      );
      return;
    }
    _busy = true;
    try {
      final String? productRef = await Navigator.of(context).push<String?>(
        MaterialPageRoute<String?>(builder: (BuildContext _) => const ManualAddScreen()),
      );
      if (productRef != null && mounted) {
        // Same follow-up as UnknownProductScreen._finishCreated: when a
        // shopping trip is active the new product is handled by the shopping
        // scan flow, then the product card opens.
        await handleShoppingScanProduct(
          context: context,
          ref: ref,
          productRef: productRef,
        );
        if (!mounted) {
          return;
        }
        await _openCard(productRef);
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> _retryCamera(MobileScannerController controller) async {
    try {
      await controller.start();
    } on Object {
      // Rendered from controller.value.error via errorBuilder.
    }
  }

  Future<void> _toggleTorch(MobileScannerController controller) async {
    try {
      await controller.toggleTorch();
    } on Object {
      // No flash unit or camera not ready.
    }
  }

  Future<void> _setZoom(MobileScannerController controller, double value) async {
    if (!controller.value.isRunning) {
      return;
    }
    try {
      await controller.setZoomScale(value);
    } on Object {
      // Camera stopped between the check and the call.
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MobileScannerController controller = _controller;
    final String contextName = activeContextName(
      context,
      ref.watch(activeSpaceProvider),
      ref.watch(manifestProvider),
    );
    final ShoppingList? activeShoppingList = ref.watch(activeShoppingListProvider);
    final ScannerPurpose purpose = ref.watch(scannerPurposeProvider);
    final bool inviteMode = purpose == ScannerPurpose.invite;
    final ThemeData scannerTheme = AppTheme.dark(accent: ref.watch(appAccentProvider));
    final Color scannerAccent = scannerTheme.colorScheme.primary;

    final bool interceptBack = widget.active && inviteMode;
    return PopScope(
      canPop: !interceptBack,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop && interceptBack) {
          _cancelInviteMode();
        }
      },
      child: Theme(
      data: scannerTheme,
      child: Scaffold(
        backgroundColor: ScannerColors.background,
        body: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final Size scannerSize = constraints.biggest;
                final Rect? scanWindow = scannerSize.isEmpty
                    ? null
                    : scannerScanWindow(scannerSize);
                return Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    MobileScanner(
              controller: controller,
              onDetect: _onDetect,
              fit: BoxFit.cover,
              tapToFocus: false,
              scanWindow: scanWindow,
              placeholderBuilder: (BuildContext context) =>
                  const ColoredBox(color: ScannerColors.background),
              errorBuilder: (BuildContext context, MobileScannerException error) => inviteMode
                  ? _CameraErrorView(
                      error: error,
                      onRetry: () => unawaited(_retryCamera(controller)),
                      onManual: () => unawaited(_pickFromGallery()),
                      manualLabel: l10n.scanFromGallery,
                      manualIcon: Icons.photo_library_outlined,
                    )
                  : _CameraErrorView(
                      error: error,
                      onRetry: () => unawaited(_retryCamera(controller)),
                      onEnterCode: () => unawaited(_enterCode()),
                      onManual: () => unawaited(_addManually()),
                    ),
              overlayBuilder: (BuildContext context, BoxConstraints constraints) => IgnorePointer(
                child: ScannerOverlay(
                  hint: inviteMode ? l10n.scanInviteHint : l10n.scanHint,
                  subHint: inviteMode ? null : l10n.tapToFocusHint,
                  accent: scannerAccent,
                ),
              ),
            ),
                    ValueListenableBuilder<MobileScannerState>(
                      valueListenable: controller,
                      builder: (BuildContext context, MobileScannerState camera, Widget? _) {
                        if (camera.error != null && !camera.isRunning) {
                          // Keep the camera error actions (Retry / Enter code /
                          // Manually) tappable.
                          return const SizedBox.shrink();
                        }
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapDown: (TapDownDetails details) =>
                              _handleFocusTap(details, scannerSize),
                          child: const SizedBox.expand(),
                        );
                      },
                    ),
                    if (_focusTap != null)
                      Positioned(
                        left: _focusTap!.dx - 24,
                        top: _focusTap!.dy - 24,
                        child: IgnorePointer(
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: scannerAccent, width: 2),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            ValueListenableBuilder<MobileScannerState>(
              valueListenable: controller,
              builder: (BuildContext context, MobileScannerState camera, Widget? _) {
                final bool failed = camera.error != null && !camera.isRunning;
                final bool starting = !camera.isRunning && camera.error == null;
                final bool torchOn = camera.torchState == TorchState.on;
                final double zoom = camera.zoomScale.clamp(0.0, 1.0);
                const ButtonStyle compact = ButtonStyle(
                  padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
                    EdgeInsets.symmetric(horizontal: 12),
                  ),
                );

                return SafeArea(
                  child: Stack(
                    children: <Widget>[
                      if (starting)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: Center(
                              child: _StartingIndicator(label: l10n.cameraStarting),
                            ),
                          ),
                        ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: <Color>[
                                ScannerColors.transparent,
                                ScannerColors.gradientMid,
                                ScannerColors.background,
                              ],
                            ),
                          ),
                          padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 560),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  if (inviteMode)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Wrap(
                                        alignment: WrapAlignment.center,
                                        children: <Widget>[
                                          _ScannerPill(
                                            icon: Icons.qr_code_2,
                                            label: l10n.joinQrTitle,
                                            style: scannerTheme.textTheme.labelSmall,
                                          ),
                                        ],
                                      ),
                                    )
                                  else
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 10),
                                      child: Wrap(
                                        alignment: WrapAlignment.center,
                                        spacing: 8,
                                        runSpacing: 6,
                                        children: <Widget>[
                                          Semantics(
                                            button: true,
                                            label: l10n.contextTargetLabel(contextName),
                                            child: Material(
                                              type: MaterialType.transparency,
                                              child: InkWell(
                                                key: const ValueKey<String>('scannerContextTarget'),
                                                borderRadius: BorderRadius.circular(AppRadii.pill),
                                                onTap: () => unawaited(
                                                  showContextSwitcherSheet(
                                                    context,
                                                    ref,
                                                    writableOnly: true,
                                                  ),
                                                ),
                                                child: _ScannerPill(
                                                  icon:
                                                      ref.watch(activeSpaceProvider) == Space.personal
                                                      ? Icons.lock_outline
                                                      : Icons.group_outlined,
                                                  label: l10n.contextTargetLabel(contextName),
                                                  style: scannerTheme.textTheme.labelSmall,
                                                  trailing: const Icon(
                                                    Icons.arrow_drop_down,
                                                    color: ScannerColors.onSurface,
                                                    size: 18,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          if (activeShoppingList != null)
                                            Semantics(
                                              button: true,
                                              label: l10n.shoppingScanListTarget(
                                                activeShoppingList.name,
                                              ),
                                              child: Material(
                                                type: MaterialType.transparency,
                                                child: InkWell(
                                                  key: const ValueKey<String>(
                                                    'scannerShoppingTarget',
                                                  ),
                                                  borderRadius: BorderRadius.circular(AppRadii.pill),
                                                  onTap: () =>
                                                      unawaited(_openShoppingListSheet()),
                                                  child: _ScannerPill(
                                                    icon: Icons.shopping_cart_checkout,
                                                    label: l10n.shoppingScanListTarget(
                                                      activeShoppingList.name,
                                                    ),
                                                    style: scannerTheme.textTheme.labelSmall,
                                                    trailing: const Icon(
                                                      Icons.arrow_drop_down,
                                                      color: ScannerColors.onSurface,
                                                      size: 18,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  if (!failed)
                                    Row(
                                      children: <Widget>[
                                        if (!inviteMode) ...<Widget>[
                                          IconButton.filledTonal(
                                            key: const ValueKey<String>('scannerGalleryButton'),
                                            onPressed: () => unawaited(_pickFromGallery()),
                                            tooltip: l10n.scanFromGallery,
                                            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                                            icon: const Icon(Icons.photo_library_outlined),
                                          ),
                                          const SizedBox(width: 4),
                                        ],
                                        const Icon(
                                          Icons.zoom_in,
                                          color: ScannerColors.muted,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 2),
                                        Expanded(
                                          child: SliderTheme(
                                            data: SliderTheme.of(context).copyWith(
                                              trackHeight: 3,
                                              activeTrackColor: scannerAccent,
                                              inactiveTrackColor: ScannerColors.outline,
                                              thumbColor: scannerAccent,
                                              overlayColor: scannerAccent.withValues(alpha: 0.18),
                                              thumbShape: const RoundSliderThumbShape(
                                                enabledThumbRadius: 7,
                                              ),
                                              overlayShape: const RoundSliderOverlayShape(
                                                overlayRadius: 16,
                                              ),
                                            ),
                                            child: Slider(
                                              value: zoom,
                                              onChanged: (double value) => unawaited(
                                                _setZoom(controller, value),
                                              ),
                                              semanticFormatterCallback: (double value) =>
                                                  l10n.zoomPercent((value * 100).round()),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 2),
                                        // Compact natural-width value that follows the
                                        // system text size (no fixed box / FittedBox).
                                        // The slider announces the full "Zoom: N%" for
                                        // TalkBack, so the visible copy is excluded
                                        // there to avoid a double read.
                                        ExcludeSemantics(
                                          child: Text(
                                            l10n.zoomValue((zoom * 100).round()),
                                            key: const ValueKey<String>('scannerZoomLabel'),
                                            maxLines: 1,
                                            softWrap: false,
                                            style: scannerTheme.textTheme.labelSmall?.copyWith(
                                              color: ScannerColors.muted,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        IconButton.filledTonal(
                                          onPressed: () => unawaited(_toggleTorch(controller)),
                                          tooltip: torchOn ? l10n.torchOff : l10n.torchOn,
                                          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                                          icon: Icon(torchOn ? Icons.flashlight_on : Icons.flashlight_off),
                                        ),
                                      ],
                                    ),
                                  if (inviteMode)
                                    Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: OutlinedButton.icon(
                                            onPressed: _cancelInviteMode,
                                            style: compact,
                                            icon: const Icon(Icons.close, size: 18),
                                            label: Text(
                                              l10n.cancel,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: FilledButton.icon(
                                            onPressed: () => unawaited(_pickFromGallery()),
                                            style: compact,
                                            icon: const Icon(Icons.photo_library_outlined, size: 18),
                                            label: Text(
                                              l10n.scanFromGallery,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  else ...<Widget>[
                                    const SizedBox(height: 8),
                                    Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: OutlinedButton.icon(
                                            onPressed: () => unawaited(_enterCode()),
                                            style: compact,
                                            icon: const Icon(Icons.keyboard, size: 18),
                                            label: Text(
                                              l10n.enterCode,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: FilledButton.icon(
                                            onPressed: () => unawaited(_addManually()),
                                            style: compact,
                                            icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                                            label: Text(
                                              l10n.scanManualAction,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _StartingIndicator extends StatelessWidget {
  const _StartingIndicator({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: ScannerColors.panel,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: ScannerColors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

class _CameraErrorView extends StatelessWidget {
  const _CameraErrorView({
    required this.error,
    required this.onRetry,
    this.onEnterCode,
    required this.onManual,
    this.manualLabel,
    this.manualIcon,
  });

  final MobileScannerException error;
  final VoidCallback onRetry;
  final VoidCallback? onEnterCode;
  final VoidCallback onManual;
  final String? manualLabel;
  final IconData? manualIcon;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool denied = error.errorCode == MobileScannerErrorCode.permissionDenied;
    final String message = denied
        ? l10n.cameraPermissionDenied
        : l10n.cameraErrorGeneric(error.errorDetails?.message ?? error.errorCode.name);

    return ColoredBox(
      color: ScannerColors.background,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(32, 0, 32, 150),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.no_photography_outlined,
                    color: ScannerColors.faint,
                    size: 56,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.cameraErrorTitle,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: ScannerColors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: ScannerColors.muted,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: <Widget>[
                      FilledButton.icon(
                        onPressed: onRetry,
                        icon: const Icon(Icons.refresh),
                        label: Text(l10n.retry),
                      ),
                      if (onEnterCode != null)
                        OutlinedButton.icon(
                          onPressed: onEnterCode,
                          icon: const Icon(Icons.keyboard),
                          label: Text(l10n.enterCode),
                        ),
                      OutlinedButton.icon(
                        onPressed: onManual,
                        icon: Icon(manualIcon ?? Icons.add_a_photo_outlined),
                        label: Text(manualLabel ?? l10n.scanManualAction),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScannerPill extends StatelessWidget {
  const _ScannerPill({
    required this.icon,
    required this.label,
    required this.style,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final TextStyle? style;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: ScannerColors.scrim,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: ScannerColors.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, color: ScannerColors.onSurface, size: 16),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 240),
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: style?.copyWith(color: ScannerColors.onSurface),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
