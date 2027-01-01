import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/tastememory_repository.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/ui/profile_avatar.dart';
import '../../core/ui/status_badge.dart';
import '../../core/ui/verdict_style.dart';
import '../../l10n/generated/app_localizations.dart';
import 'create_group_screen.dart';
import 'group_actions.dart';
import 'group_profile_screen.dart';
import 'import_flow.dart';
import 'invite_paste_flow.dart';
import 'join_qr_screen.dart';

enum _GroupAction { select, edit, leave, rejoin, remove }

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
          ] else ...<Widget>[
            for (final GroupManifest manifest in manifests)
              if (!_isArchived(manifest, me))
                _GroupCard(
                  manifest: manifest,
                  me: me,
                  isActive:
                      activeSpace == Space.group && activeGroupId == manifest.groupId,
                  archived: false,
                  onSelect: () => _select(context, ref, manifest),
                  onAction: (_GroupAction action) =>
                      _handleAction(context, ref, manifest, action),
                ),
            if (manifests.any((GroupManifest m) => _isArchived(m, me))) ...<Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
                child: Text(
                  l10n.groupArchiveSection,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              for (final GroupManifest manifest in manifests)
                if (_isArchived(manifest, me))
                  _GroupCard(
                    manifest: manifest,
                    me: me,
                    isActive:
                        activeSpace == Space.group && activeGroupId == manifest.groupId,
                    archived: true,
                    onSelect: () => _select(context, ref, manifest),
                    onAction: (_GroupAction action) =>
                        _handleAction(context, ref, manifest, action),
                  ),
            ],
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext _) => const CreateGroupScreen(),
                  ),
                ),
                icon: const Icon(Icons.group_add_outlined),
                label: Text(l10n.groupCreateAction),
              ),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (BuildContext _) => const JoinQrScreen()),
                ),
                icon: const Icon(Icons.qr_code_2),
                label: Text(l10n.groupJoinQrAction),
              ),
              OutlinedButton.icon(
                onPressed: () => pasteInviteLinkFlow(context),
                icon: const Icon(Icons.content_paste_go),
                label: Text(l10n.joinQrPasteAction),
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
      case _GroupAction.edit:
        await _edit(context, manifest);
      case _GroupAction.leave:
        await leaveGroupFlow(context, ref, manifest);
      case _GroupAction.rejoin:
        await rejoinGroupFlow(context, ref, manifest);
      case _GroupAction.remove:
        await removeGroupFlow(context, ref, manifest);
    }
  }

  Future<void> _edit(BuildContext context, GroupManifest manifest) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => GroupProfileScreen(groupId: manifest.groupId),
      ),
    );
  }
}

bool _isArchived(GroupManifest manifest, AuthorProfile? me) {
  final GroupMember? mine = me == null ? null : manifest.memberById(me.id);
  return mine == null || mine.leftAt != null;
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.manifest,
    required this.me,
    required this.isActive,
    required this.archived,
    required this.onSelect,
    required this.onAction,
  });

  final GroupManifest manifest;
  final AuthorProfile? me;
  final bool isActive;
  final bool archived;
  final VoidCallback onSelect;
  final ValueChanged<_GroupAction> onAction;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final GroupMember? mine = me == null ? null : manifest.memberById(me!.id);
    final bool iLeft = mine?.leftAt != null;
    final bool iRemoved = mine?.removedAt != null;
    final bool canEditProfile = mine != null &&
        !iLeft &&
        !iRemoved &&
        mine.role != MemberRole.viewer;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: archived ? theme.colorScheme.surfaceContainerLow : null,
      child: ListTile(
        onTap: onSelect,
        contentPadding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
        leading: ProfileAvatar(
          emoji: manifest.emoji,
          avatar: manifest.avatar,
          size: 40,
          backgroundColor: isActive
              ? theme.colorScheme.primaryContainer
              : theme.colorScheme.surfaceContainerHighest,
        ),
        title: Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(manifest.name, style: theme.textTheme.titleMedium),
            if (isActive)
              StatusBadge(
                text: l10n.groupActiveBadge,
                color: theme.colorScheme.primaryContainer,
                onColor: theme.colorScheme.onPrimaryContainer,
              ),
            if (iLeft) ...<Widget>[
              StatusBadge(
                text: l10n.groupLeftBadge,
                color: theme.colorScheme.errorContainer,
                onColor: theme.colorScheme.onErrorContainer,
              ),
              StatusBadge(
                text: l10n.groupLeftReadOnlyBadge,
                color: theme.colorScheme.surfaceContainerHighest,
                onColor: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ],
        ),
        subtitle: Text(
          <String>[
            mine == null ? l10n.groupNotMember : roleLabel(l10n, mine.role),
            l10n.groupMembersCount(manifest.visibleMemberCount),
          ].join(' · '),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (archived)
              IconButton(
                tooltip: l10n.groupRemoveAction,
                icon: const Icon(Icons.delete_outline),
                onPressed: () => onAction(_GroupAction.remove),
              ),
            PopupMenuButton<_GroupAction>(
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
              if (canEditProfile)
                PopupMenuItem<_GroupAction>(
                  value: _GroupAction.edit,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.edit_outlined),
                    title: Text(l10n.groupEditAction),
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
              if (!iRemoved)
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
          ],
        ),
      ),
    );
  }
}
