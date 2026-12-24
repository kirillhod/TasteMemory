import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/sync_core/invite.dart';
import '../../core/ui/freshness.dart';
import '../../core/ui/profile_avatar.dart';
import '../../core/ui/verdict_style.dart';
import '../../l10n/generated/app_localizations.dart';
import '../settings/settings_screen.dart';
import 'family_empty_state.dart';
import 'group_export.dart';
import 'groups_screen.dart';
import 'import_flow.dart';
import 'invite_screen.dart';
import 'sync_now_screen.dart';
import 'widgets/context_switcher.dart';

/// S6 (Phase 1 part): S6.0 when there is no group; otherwise the group panel
/// with invite QR, file export/import, members, roles and per-author freshness.
class FamilyPage extends ConsumerWidget {
  const FamilyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final GroupManifest? manifest = ref.watch(manifestProvider);

    if (manifest == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.groupTitle)),
        body: const FamilyEmptyState(),
      );
    }

    final ThemeData theme = Theme.of(context);
    final AuthorProfile? me = ref.watch(myProfileProvider);
    final List<AuthorProfile> authors = ref.watch(authorsProvider).value ?? const <AuthorProfile>[];
    final Map<String, AuthorProfile> authorsById = <String, AuthorProfile>{
      for (final AuthorProfile a in authors) a.id: a,
    };
    final Map<String, DateTime> groupFreshness =
        ref.watch(freshnessProvider).value?[manifest.groupId] ?? const <String, DateTime>{};
    final GroupMember? myMember = me == null ? null : manifest.memberById(me.id);
    final bool iAmOwner = myMember?.role == MemberRole.owner && myMember?.leftAt == null;
    final bool iLeft = myMember?.leftAt != null;
    final DateTime now = DateTime.now();
    final String invitePayload = Invite.fromManifest(manifest).toUri().toString();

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
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: QrImageView(
                          data: invitePayload,
                          version: QrVersions.auto,
                          size: 96,
                          backgroundColor: Colors.white,
                          eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Colors.black),
                          dataModuleStyle: const QrDataModuleStyle(
                            dataModuleShape: QrDataModuleShape.square,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.groupInviteTitle,
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(manifest.name, style: theme.textTheme.titleLarge),
                            const SizedBox(height: 6),
                            Text(
                              l10n.inviteBody,
                              style: theme.textTheme.bodySmall?.copyWith(height: 1.35),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (BuildContext _) => InviteScreen(manifest: manifest),
                          ),
                        ),
                        icon: const Icon(Icons.qr_code_2),
                        label: Text(l10n.inviteTitle),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => exportInviteFlow(context, ref, manifest),
                        icon: const Icon(Icons.save_alt),
                        label: Text(l10n.inviteSaveFile),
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
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      FilledButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (BuildContext _) => const SyncNowScreen()),
                        ),
                        icon: const Icon(Icons.sync),
                        label: Text(l10n.groupSyncAction),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => exportGroupFlow(context, ref),
                        icon: const Icon(Icons.upload_file_outlined),
                        label: Text(l10n.groupExportAction),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => exportGroupWithPhotosFlow(context, ref),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: Text(l10n.groupExportWithPhotosAction),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => startImportFlow(context, ref),
                        icon: const Icon(Icons.download_outlined),
                        label: Text(l10n.groupImportAction),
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
                  for (final GroupMember member in manifest.members)
                    _MemberTile(
                      member: member,
                      isMe: member.id == me?.id,
                      author: authorsById[member.id],
                      lastReceivedAt: member.id == me?.id ? null : groupFreshness[member.id],
                      now: now,
                      canEditRole: iAmOwner && member.id != me?.id && member.role != MemberRole.owner,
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
                          messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailed(error.toString()))));
                        }
                      },
                    ),
                  const SizedBox(height: 4),
                  if (iLeft)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        FilledButton.icon(
                          onPressed: () async {
                            final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
                            await ref.read(repositoryProvider).rejoinGroup();
                            messenger.showSnackBar(SnackBar(content: Text(l10n.groupRejoined)));
                          },
                          icon: const Icon(Icons.login_outlined),
                          label: Text(l10n.groupRejoinAction),
                        ),
                        OutlinedButton.icon(
                          onPressed: () async {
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
                            if (confirmed == true && context.mounted) {
                              final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
                              await ref.read(repositoryProvider).removeGroupFromDevice(manifest.groupId);
                              messenger.showSnackBar(SnackBar(content: Text(l10n.groupRemoveDone)));
                            }
                          },
                          icon: const Icon(Icons.delete_outline),
                          label: Text(l10n.groupRemoveAction),
                        ),
                      ],
                    )
                  else if (myMember != null)
                    OutlinedButton.icon(
                      onPressed: () async {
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
                        if (confirmed == true && context.mounted) {
                          final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
                          await ref.read(repositoryProvider).leaveGroup();
                          messenger.showSnackBar(SnackBar(content: Text(l10n.groupLeftDone)));
                        }
                      },
                      icon: const Icon(Icons.logout_outlined),
                      label: Text(l10n.groupLeaveAction),
                    ),
                ],
              ),
            ),
          ),
        ],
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
    this.onRoleSelected,
  });

  final GroupMember member;
  final bool isMe;
  final AuthorProfile? author;
  final DateTime? lastReceivedAt;
  final DateTime now;
  final bool canEditRole;
  final ValueChanged<MemberRole>? onRoleSelected;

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
                    if (isMe) _Badge(text: l10n.groupMeBadge, color: theme.colorScheme.primaryContainer, onColor: theme.colorScheme.onPrimaryContainer),
                    if (left) _Badge(text: l10n.groupLeftBadge, color: theme.colorScheme.errorContainer, onColor: theme.colorScheme.onErrorContainer),
                  ],
                ),
                const SizedBox(height: 2),
                Text(roleLabel(l10n, member.role), style: theme.textTheme.bodySmall),
                const SizedBox(height: 2),
                Text(freshness, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
              ],
            ),
          ),
          if (canEditRole && !left && onRoleSelected != null)
            PopupMenuButton<MemberRole>(
              tooltip: l10n.groupRoleMenu,
              onSelected: onRoleSelected,
              itemBuilder: (BuildContext context) => <PopupMenuEntry<MemberRole>>[
                for (final MemberRole role in const <MemberRole>[MemberRole.editor, MemberRole.viewer])
                  PopupMenuItem<MemberRole>(
                    value: role,
                    child: Row(
                      children: <Widget>[
                        if (member.role == role) const Icon(Icons.check, size: 18),
                        if (member.role == role) const SizedBox(width: 6),
                        Text(roleLabel(l10n, role)),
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
      child: Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: onColor)),
    );
  }
}
