import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/setting_keys.dart';
import '../../core/data/tastememory_repository.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../l10n/generated/app_localizations.dart';
import 'create_group_screen.dart';
import 'join_qr_screen.dart';

/// FTUE "With a group": choose between creating a group and joining one.
/// Leaving without a group falls back to Personal so the user lands in a
/// working catalog with the first-product guide; a group can be created or
/// joined later from the Group tab.
class GroupStartScreen extends ConsumerStatefulWidget {
  const GroupStartScreen({super.key});

  @override
  ConsumerState<GroupStartScreen> createState() => _GroupStartScreenState();
}

class _GroupStartScreenState extends ConsumerState<GroupStartScreen> {
  bool _busy = false;

  Future<void> _fallbackToPersonal() async {
    final TasteMemoryRepository repo = ref.read(repositoryProvider);
    await repo.setSetting(SettingKeys.defaultSpace, Space.personal.name);
    ref.read(spaceSelectionProvider.notifier).select(Space.personal);
  }

  Future<void> _leave() async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    final NavigatorState navigator = Navigator.of(context);
    try {
      if (ref.read(manifestsProvider).isEmpty) {
        await _fallbackToPersonal();
      }
    } on Object {
      // Best-effort fallback; the user still leaves this route.
    }
    if (mounted) {
      navigator.pop();
    }
  }

  Future<void> _openCreate() async {
    if (_busy) {
      return;
    }
    // Replace this route instead of waiting for the pushed one: the create
    // flow replaces itself with the invite screen, so awaiting `push` would
    // resume while the invite is on top and pop it by mistake.
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (BuildContext _) => const CreateGroupScreen()),
    );
  }

  Future<void> _openJoin() async {
    if (_busy) {
      return;
    }
    final NavigatorState navigator = Navigator.of(context);
    await navigator.push(
      MaterialPageRoute<void>(builder: (BuildContext _) => const JoinQrScreen()),
    );
    if (mounted && ref.read(manifestsProvider).isNotEmpty) {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) {
          unawaited(_leave());
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            icon: const Icon(Icons.close),
            onPressed: _busy ? null : _leave,
          ),
          title: Text(l10n.groupStartTitle),
        ),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: <Widget>[
            Text(
              l10n.groupStartBody,
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.4),
            ),
            const SizedBox(height: 24),
            _StartOptionCard(
              icon: Icons.group_add_outlined,
              title: l10n.groupStartCreate,
              subtitle: l10n.groupStartCreateHint,
              onTap: _busy ? null : _openCreate,
            ),
            const SizedBox(height: 12),
            _StartOptionCard(
              icon: Icons.qr_code_2,
              title: l10n.groupStartJoin,
              subtitle: l10n.groupStartJoinHint,
              onTap: _busy ? null : _openJoin,
            ),
            const SizedBox(height: 20),
            Center(
              child: TextButton(
                onPressed: _busy ? null : _leave,
                child: Text(l10n.groupStartLater),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StartOptionCard extends StatelessWidget {
  const _StartOptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundColor: theme.colorScheme.onPrimaryContainer,
                child: Icon(icon),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
