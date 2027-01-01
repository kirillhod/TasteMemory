import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/sync_core/invite.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/data_state_view.dart';
import '../../core/ui/freshness.dart';
import '../../core/ui/profile_avatar.dart';
import '../../core/ui/readable_width.dart';
import '../../core/ui/status_badge.dart';
import '../../core/ui/verdict_style.dart';
import '../../l10n/generated/app_localizations.dart';
import '../settings/settings_screen.dart';
import 'group_empty_state.dart';
import 'group_actions.dart';
import 'group_export.dart';
import 'group_profile_screen.dart';
import 'groups_screen.dart';
import 'import_flow.dart';
import 'invite_screen.dart';
import 'sync_now_screen.dart';
import 'widgets/context_switcher.dart';
import 'widgets/read_only_banner.dart';
import '../../core/ui/app_error.dart';

/// S6 (Phase 1 part): S6.0 when there is no group; otherwise the group panel
/// with invite QR, file export/import, members, roles and per-author freshness.
class GroupPage extends ConsumerWidget {
  const GroupPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<Map<String, String>> settingsAsync = ref.watch(settingsProvider);
    if (firstAsyncError(<AsyncValue<dynamic>>[settingsAsync]) != null ||
        isAsyncLoading(<AsyncValue<dynamic>>[settingsAsync])) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.groupTitle)),
        body: DataStateView(
          loading: isAsyncLoading(<AsyncValue<dynamic>>[settingsAsync]),
          error: firstAsyncError(<AsyncValue<dynamic>>[settingsAsync]),
          onRetry: () => ref.invalidate(settingsProvider),
          child: const SizedBox.shrink(),
        ),
      );
    }
    final GroupManifest? manifest = ref.watch(manifestProvider);

    if (manifest == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.groupTitle)),
        body: const GroupEmptyState(),
      );
    }

    final ThemeData theme = Theme.of(context);
    final AuthorProfile? me = ref.watch(myProfileProvider);
    final AsyncValue<List<AuthorProfile>> authorsAsync = ref.watch(authorsProvider);
    final AsyncValue<Map<String, Map<String, DateTime>>> freshnessAsync =
        ref.watch(freshnessProvider);
    final Object? groupError = firstAsyncError(<AsyncValue<dynamic>>[
      authorsAsync,
      freshnessAsync,
    ]);
    final bool groupLoading = isAsyncLoading(<AsyncValue<dynamic>>[
      authorsAsync,
      freshnessAsync,
    ]);
    final List<AuthorProfile> authors = authorsAsync.value ?? const <AuthorProfile>[];
    final Map<String, AuthorProfile> authorsById = <String, AuthorProfile>{
      for (final AuthorProfile a in authors) a.id: a,
    };
    final Map<String, DateTime> groupFreshness =
        freshnessAsync.value?[manifest.groupId] ?? const <String, DateTime>{};
    final GroupMember? myMember = me == null ? null : manifest.memberById(me.id);
    final bool iAmOwner = myMember?.role == MemberRole.owner &&
        myMember?.leftAt == null &&
        myMember?.removedAt == null;
    final bool iLeft = myMember?.leftAt != null;
    final bool iRemoved = myMember?.removedAt != null;
    final bool canWrite = myMember != null &&
        !iLeft &&
        !iRemoved &&
        myMember.role != MemberRole.viewer;
    final DateTime now = DateTime.now();
    final String invitePayload = Invite.fromManifest(manifest).toWebUri().toString();

    return Scaffold(
      appBar: AppBar(
        title: const GroupContextSwitcher(),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.groupsManageAction,
            icon: const Icon(Icons.groups_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (BuildContext _) => const GroupsScreen()),
            ),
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
        child: DataStateView(
          loading: groupLoading,
          error: groupError,
          onRetry: () {
            ref.invalidate(authorsProvider);
            ref.invalidate(freshnessProvider);
          },
          child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          const ReadOnlyBanner(),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      ProfileAvatar(
                        emoji: manifest.emoji,
                        avatar: manifest.avatar,
                        size: 40,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.groupInviteTitle,
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 2),
                            Text(manifest.name, style: theme.textTheme.titleLarge),
                          ],
                        ),
                      ),
                      if (canWrite)
                        IconButton(
                          tooltip: l10n.groupEditAction,
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (BuildContext _) =>
                                  GroupProfileScreen(groupId: manifest.groupId),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppRadii.md),
                      ),
                      child: QrImageView(
                        data: invitePayload,
                        version: QrVersions.auto,
                        size: 148,
                        backgroundColor: Colors.white,
                        eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Colors.black),
                        dataModuleStyle: const QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.inviteBody,
                    style: theme.textTheme.bodySmall?.copyWith(height: 1.35),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (BuildContext _) => InviteScreen(manifest: manifest),
                            ),
                          ),
                          icon: const Icon(Icons.qr_code_2),
                          label: Text(l10n.inviteTitle),
                        ),
                      ),
                      const SizedBox(width: 8),
                      PopupMenuButton<String>(
                        tooltip: l10n.groupMoreActions,
                        icon: const Icon(Icons.more_horiz),
                        onSelected: (String value) {
                          if (value == 'share') {
                            unawaited(shareInviteFlow(context, ref, manifest));
                          } else if (value == 'save_invite') {
                            unawaited(exportInviteFlow(context, ref, manifest));
                          }
                        },
                        itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                          PopupMenuItem<String>(
                            value: 'share',
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.share_outlined),
                              title: Text(l10n.inviteShare),
                            ),
                          ),
                          PopupMenuItem<String>(
                            value: 'save_invite',
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.save_alt),
                              title: Text(l10n.inviteSaveFile),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (BuildContext _) => const SyncNowScreen()),
                          ),
                          icon: const Icon(Icons.sync),
                          label: Text(l10n.groupSyncAction),
                        ),
                      ),
                      const SizedBox(width: 8),
                      PopupMenuButton<String>(
                        tooltip: l10n.groupExportImportMenu,
                        icon: const Icon(Icons.more_horiz),
                        onSelected: (String value) {
                          if (value == 'share') {
                            unawaited(shareGroupFlow(context, ref));
                          } else if (value == 'save') {
                            unawaited(openGroupSaveMenu(context, ref));
                          } else if (value == 'import') {
                            unawaited(startImportFlow(context, ref));
                          }
                        },
                        itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                          PopupMenuItem<String>(
                            value: 'share',
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.share_outlined),
                              title: Text(l10n.groupShareAction),
                            ),
                          ),
                          PopupMenuItem<String>(
                            value: 'save',
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.save_alt),
                              title: Text(l10n.groupSaveAction),
                            ),
                          ),
                          PopupMenuItem<String>(
                            value: 'import',
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.download_outlined),
                              title: Text(l10n.groupImportAction),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(l10n.groupExportHint, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.groupMembersTitle,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  for (final GroupMember member in manifest.visibleMembers)
                    _MemberTile(
                      member: member,
                      isMe: member.id == me?.id,
                      author: authorsById[member.id],
                      lastReceivedAt: member.id == me?.id ? null : groupFreshness[member.id],
                      now: now,
                      canEditRole:
                          iAmOwner && member.id != me?.id && member.role != MemberRole.owner,
                      canRemove:
                          iAmOwner && member.id != me?.id && member.role != MemberRole.owner,
                      onRoleSelected: (MemberRole role) async {
                        final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
                        try {
                          await ref.read(repositoryProvider).updateMemberRole(
                            memberId: member.id,
                            role: role,
                          );
                          messenger.showSnackBar(
                            SnackBar(content: Text(l10n.groupRoleUpdated(member.name, roleLabel(l10n, role)))),
                          );
                        } on Object catch (error) {
                          messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailed(appErrorMessage(l10n, error)))));
                        }
                      },
                      onRemove: () => removeMemberFlow(context, ref, manifest, member),
                    ),
                  const SizedBox(height: 4),
                  if (iLeft && iRemoved)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        l10n.groupRemovedNotice,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ),
                  if (iLeft)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        if (!iRemoved)
                          FilledButton.icon(
                            onPressed: () => rejoinGroupFlow(context, ref, manifest),
                            icon: const Icon(Icons.login_outlined),
                            label: Text(l10n.groupRejoinAction),
                          ),
                        OutlinedButton.icon(
                          onPressed: () => removeGroupFlow(context, ref, manifest),
                          icon: const Icon(Icons.delete_outline),
                          label: Text(l10n.groupRemoveAction),
                        ),
                      ],
                    )
                  else if (myMember != null)
                    OutlinedButton.icon(
                      onPressed: () => leaveGroupFlow(context, ref, manifest),
                      icon: const Icon(Icons.logout_outlined),
                      label: Text(l10n.groupLeaveAction),
                    ),
                ],
              ),
            ),
          ),
        ],
        ),
          ),
        ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({
    required this.member,
    required this.isMe,
    required this.author,
    required this.lastReceivedAt,
    required this.now,
    this.canEditRole = false,
    this.canRemove = false,
    this.onRoleSelected,
    this.onRemove,
  });

  final GroupMember member;
  final bool isMe;
  final AuthorProfile? author;
  final DateTime? lastReceivedAt;
  final DateTime now;
  final bool canEditRole;
  final bool canRemove;
  final ValueChanged<MemberRole>? onRoleSelected;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final bool left = member.leftAt != null;
    final String freshness = isMe
        ? l10n.freshnessThisDevice
        : formatFreshness(l10n, lastReceivedAt, now);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ProfileAvatar(
            emoji: member.emoji,
            avatar: member.avatar ?? author?.avatar,
            size: 40,
            backgroundColor: left ? theme.colorScheme.surfaceContainerHighest : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      member.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: left ? theme.colorScheme.outline : null,
                      ),
                    ),
                    if (isMe) StatusBadge(text: l10n.groupMeBadge, color: theme.colorScheme.primaryContainer, onColor: theme.colorScheme.onPrimaryContainer),
                    if (left) StatusBadge(text: l10n.groupLeftBadge, color: theme.colorScheme.errorContainer, onColor: theme.colorScheme.onErrorContainer),
                  ],
                ),
                const SizedBox(height: 2),
                Text(roleLabel(l10n, member.role), style: theme.textTheme.bodySmall),
                const SizedBox(height: 2),
                Text(freshness, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
              ],
            ),
          ),
          if ((canEditRole && !left && onRoleSelected != null) ||
              (canRemove && onRemove != null))
            PopupMenuButton<String>(
              tooltip: l10n.groupRoleMenu,
              onSelected: (String value) {
                if (value == 'remove') {
                  onRemove?.call();
                  return;
                }
                for (final MemberRole role in MemberRole.values) {
                  if (role.name == value) {
                    onRoleSelected?.call(role);
                    return;
                  }
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                if (canEditRole && !left && onRoleSelected != null)
                  for (final MemberRole role in const <MemberRole>[
                    MemberRole.editor,
                    MemberRole.viewer,
                  ])
                    PopupMenuItem<String>(
                      value: role.name,
                      child: Row(
                        children: <Widget>[
                          if (member.role == role) const Icon(Icons.check, size: 18),
                          if (member.role == role) const SizedBox(width: 6),
                          Text(roleLabel(l10n, role)),
                        ],
                      ),
                    ),
                if (canRemove && onRemove != null)
                  PopupMenuItem<String>(
                    value: 'remove',
                    child: Row(
                      children: <Widget>[
                        const Icon(Icons.person_remove_outlined, size: 18),
                        const SizedBox(width: 6),
                        Flexible(child: Text(l10n.groupRemoveMemberAction)),
                      ],
                    ),
                  ),
              ],
              icon: const Icon(Icons.manage_accounts_outlined),
            ),
        ],
      ),
    );
  }
}
