import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/sync_core/hotspot.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../core/ui/app_error.dart';

/// S6.5 hotspot fallback block: starts a local-only hotspot on this phone and
/// shows its SSID/password so the other phone can connect to it.
class HotspotSection extends ConsumerStatefulWidget {
  const HotspotSection({super.key});

  @override
  ConsumerState<HotspotSection> createState() => _HotspotSectionState();
}

class _HotspotSectionState extends ConsumerState<HotspotSection> {
  late final HotspotService _hotspot;
  HotspotInfo? _info;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _hotspot = ref.read(hotspotProvider);
  }

  @override
  void dispose() {
    if (_info != null) {
      unawaited(_hotspot.stop());
    }
    super.dispose();
  }

  Future<void> _start() async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      final HotspotInfo info = await _hotspot.start();
      if (!mounted) {
        // The screen went away while the hotspot was starting: stop it instead
        // of leaving the access point enabled.
        unawaited(_hotspot.stop());
        return;
      }
      setState(() {
        _info = info;
        _busy = false;
      });
    } on Object catch (error) {
      if (mounted) {
        setState(() => _busy = false);
        messenger.showSnackBar(SnackBar(content: Text(l10n.hotspotUnavailable(appErrorMessage(l10n, error)))));
      }
    }
  }

  Future<void> _stop() async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      await _hotspot.stop();
    } on Object catch (error) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.hotspotUnavailable(appErrorMessage(l10n, error)))));
      }
    } finally {
      if (mounted) {
        setState(() {
          _info = null;
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final HotspotInfo? info = _info;

    if (info == null) {
      return OutlinedButton.icon(
        onPressed: _busy ? null : () => unawaited(_start()),
        icon: const Icon(Icons.wifi_tethering),
        label: Text(l10n.hotspotAction),
      );
    }

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(l10n.hotspotTitle, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(l10n.hotspotBody, style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            SelectableText(l10n.hotspotSsid(info.ssid)),
            if (info.password.isNotEmpty) SelectableText(l10n.hotspotPassword(info.password)),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _busy ? null : () => unawaited(_stop()),
                child: Text(l10n.hotspotStop),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
