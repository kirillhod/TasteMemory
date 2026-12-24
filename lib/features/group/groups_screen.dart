import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/tastememory_repository.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/ui/verdict_style.dart';
import '../../l10n/generated/app_localizations.dart';
import '../shell/home_tab.dart';
import 'create_family_screen.dart';
import 'import_flow.dart';

enum _GroupAction { select, rename, leave, rejoin, remove }

/// Stage 2 group management (ADR-034): list every local group with its role
/// and status, select the active context, rename, leave/rejoin and remove the
/// local copy. Creating, QR-joining and file import live here too.
class GroupsScreen extends ConsumerWidget {
  const GroupsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final List<GroupManifest> manifests = ref.watch(manifestsProvider);
    final String? activeGroupId = ref.watch(activeGroupIdProvider);
    final Space activeSpace = ref.watch(activeSpaceProvider);
    final AuthorProfile? me = ref.watch(myProfileProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.groupsManageTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          if (manifests.isEmpty) ...<Widget>[
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.groupsEmpty, style: theme.textTheme.bodyMedium),
              ),
            ),
            const SizedBox(height: 12),
          ] else
            for (final GroupManifest manifest in manifests)
              _GroupCard(
                manifest: manifest,
                me: me,
                isActive:
                    activeSpace == Space.group && activeGroupId == manifest.groupId,
                onSelect: () => _select(context, ref, manifest),
                onAction: (_GroupAction action) =>
                    _handleAction(context, ref, manifest, action),
              ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext _) => const CreateFamilyScreen(),
                  ),
                ),
                icon: const Icon(Icons.group_add_outlined),
                label: Text(l10n.groupCreateAction),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  ref.read(homeTabProvider.notifier).select(HomeTab.scan);
                  Navigator.of(context).maybePop();
                },
                icon: const Icon(Icons.qr_code_2),
                label: Text(l10n.groupJoinQrAction),
              ),
              OutlinedButton.icon(
                onPressed: () => startImportFlow(context, ref),
                icon: const Icon(Icons.file_open_outlined),
                label: Text(l10n.groupImportAction),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _select(BuildContext context, WidgetRef ref, GroupManifest manifest) async {
    final TasteMemoryRepository repo = ref.read(repositoryProvider);
    await repo.setActiveGroup(manifest.groupId);
    ref.read(spaceSelectionProvider.notifier).select(Space.group);
    if (context.mounted) {
      Navigator.of(context).maybePop();
    }
  }

  Future<void> _handleAction(
    BuildContext context,
    WidgetRef ref,
    GroupManifest manifest,
    _GroupAction action,
  ) async {
    switch (action) {
      case _GroupAction.select:
        await _select(context, ref, manifest);
      case _GroupAction.rename:
        await _rename(context, ref, manifest);
      case _GroupAction.leave:
        await _leave(context, ref, manifest);
      case _GroupAction.rejoin:
        await _rejoin(context, ref, manifest);
      case _GroupAction.remove:
        await _remove(context, ref, manifest);
    }
  }

  Future<void> _rename(BuildContext context, WidgetRef ref, GroupManifest manifest) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String? name = await showDialog<String>(
      context: context,
      builder: (BuildContext ctx) => _RenameGroupDialog(initialName: manifest.name),
    );
    if (name == null) {
      return;
    }
    if (name.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.groupRenameRequired)));
      return;
    }
    try {
      await ref.read(repositoryProvider).updateGroupName(name, groupId: manifest.groupId);
      messenger.showSnackBar(SnackBar(content: Text(l10n.groupRenamed)));
    } on Object catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailed(error.toString()))));
    }
  }

  Future<void> _leave(BuildContext context, WidgetRef ref, GroupManifest manifest) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(l10n.groupLeaveTitle),
        content: Text(l10n.groupLeaveBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.groupLeaveConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    await ref.read(repositoryProvider).leaveGroup(groupId: manifest.groupId);
    messenger.showSnackBar(SnackBar(content: Text(l10n.groupLeftDone)));
  }

  Future<void> _rejoin(BuildContext context, WidgetRef ref, GroupManifest manifest) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    await ref.read(repositoryProvider).rejoinGroup(groupId: manifest.groupId);
    messenger.showSnackBar(SnackBar(content: Text(l10n.groupRejoined)));
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, GroupManifest manifest) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(l10n.groupRemoveTitle),
        content: Text(l10n.groupRemoveBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.groupRemoveAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    await ref.read(repositoryProvider).removeGroupFromDevice(manifest.groupId);
    messenger.showSnackBar(SnackBar(content: Text(l10n.groupRemoveDone)));
  }
}

class _RenameGroupDialog extends StatefulWidget {
  const _RenameGroupDialog({required this.initialName});

  final String initialName;

  @override
  State<_RenameGroupDialog> createState() => _RenameGroupDialogState();
}

class _RenameGroupDialogState extends State<_RenameGroupDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.groupRenameTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(labelText: l10n.createGroupNameLabel),
        onSubmitted: (String value) => Navigator.of(context).pop(value.trim()),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.manifest,
    required this.me,
    required this.isActive,
    required this.onSelect,
    required this.onAction,
  });

  final GroupManifest manifest;
  final AuthorProfile? me;
  final bool isActive;
  final VoidCallback onSelect;
  final ValueChanged<_GroupAction> onAction;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final GroupMember? mine = me == null ? null : manifest.memberById(me!.id);
    final bool iLeft = mine?.leftAt != null;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onSelect,
        contentPadding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
        leading: CircleAvatar(
          backgroundColor: isActive
              ? theme.colorScheme.primaryContainer
              : theme.colorScheme.surfaceContainerHighest,
          child: Icon(
            Icons.group_outlined,
            color: isActive ? theme.colorScheme.onPrimaryContainer : theme.colorScheme.onSurfaceVariant,
          ),
        ),
        title: Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(manifest.name, style: theme.textTheme.titleMedium),
            if (isActive)
              _Badge(
                text: l10n.groupActiveBadge,
                color: theme.colorScheme.primaryContainer,
                onColor: theme.colorScheme.onPrimaryContainer,
              ),
            if (iLeft)
              _Badge(
                text: l10n.groupLeftBadge,
                color: theme.colorScheme.errorContainer,
                onColor: theme.colorScheme.onErrorContainer,
              ),
          ],
        ),
        subtitle: Text(
          <String>[
            mine == null ? l10n.groupNotMember : roleLabel(l10n, mine.role),
            l10n.groupMembersCount(manifest.members.length),
          ].join(' · '),
        ),
        trailing: PopupMenuButton<_GroupAction>(
          tooltip: l10n.groupActionsMenu,
          icon: const Icon(Icons.more_vert),
          onSelected: onAction,
          itemBuilder: (BuildContext context) => <PopupMenuEntry<_GroupAction>>[
            if (!isActive)
              PopupMenuItem<_GroupAction>(
                value: _GroupAction.select,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.check_circle_outline),
                  title: Text(l10n.groupSelectAction),
                ),
              ),
            if (mine != null && !iLeft) ...<PopupMenuEntry<_GroupAction>>[
              PopupMenuItem<_GroupAction>(
                value: _GroupAction.rename,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.edit_outlined),
                  title: Text(l10n.groupRenameAction),
                ),
              ),
              PopupMenuItem<_GroupAction>(
                value: _GroupAction.leave,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.logout_outlined),
                  title: Text(l10n.groupLeaveAction),
                ),
              ),
            ],
            if (iLeft) ...<PopupMenuEntry<_GroupAction>>[
              PopupMenuItem<_GroupAction>(
                value: _GroupAction.rejoin,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.login_outlined),
                  title: Text(l10n.groupRejoinAction),
                ),
              ),
              PopupMenuItem<_GroupAction>(
                value: _GroupAction.remove,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.delete_outline),
                  title: Text(l10n.groupRemoveAction),
                ),
              ),
            ],
            if (mine == null)
              PopupMenuItem<_GroupAction>(
                value: _GroupAction.remove,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.delete_outline),
                  title: Text(l10n.groupRemoveAction),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text, required this.color, required this.onColor});

  final String text;
  final Color color;
  final Color onColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: onColor),
      ),
    );
  }
}
