import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/tastememory_repository.dart';
import '../../../core/models/models.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/profile_avatar.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../create_family_screen.dart';
import '../groups_screen.dart';
import '../import_flow.dart';
import '../invite_paste_flow.dart';
import '../join_qr_screen.dart';

/// Display name of the active context: "Личное" or the active group name.
String activeContextName(
  BuildContext context,
  Space space,
  GroupManifest? manifest,
) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  if (space == Space.personal) {
    return l10n.spacePersonal;
  }
  return manifest?.name ?? l10n.spaceGroup;
}

class _ContextChoice {
  const _ContextChoice.personal() : value = null, action = null;
  const _ContextChoice.group(GroupManifest this.value) : action = null;
  const _ContextChoice.action(this.action) : value = null;

  final GroupManifest? value;
  final String? action;
}

/// Global context switcher shown in app bars: Personal or any local group.
class GroupContextSwitcher extends ConsumerWidget {
  const GroupContextSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Space space = ref.watch(activeSpaceProvider);
    final GroupManifest? manifest = ref.watch(manifestProvider);
    final AuthorProfile? me = ref.watch(myProfileProvider);
    final ThemeData theme = Theme.of(context);
    final String name = activeContextName(context, space, manifest);
    final bool personal = space == Space.personal;
    final bool archived = !personal && manifest != null && _isGroupArchived(manifest, me);

    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.sm),
      onTap: () => unawaited(showContextSwitcherSheet(context, ref)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (personal)
              Icon(Icons.lock_outline, size: 20, color: theme.colorScheme.primary)
            else
              ProfileAvatar(
                emoji: manifest?.emoji ?? kDefaultGroupEmoji,
                avatar: manifest?.avatar,
                size: 28,
              ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                name,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: archived ? theme.colorScheme.onSurfaceVariant : null,
                ),
              ),
            ),
            if (archived) ...<Widget>[
              const SizedBox(width: 4),
              Icon(Icons.lock_outline, size: 16, color: theme.colorScheme.onSurfaceVariant),
            ],
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }

}

/// Opens the shared context chooser (Personal or any local group). Used by the
/// app-bar switcher (full chooser), the scanner's target chip and the
/// unknown-product screen (both [writableOnly]: only Personal and groups where
/// I can write, never archived/viewer groups, ADR-077).
Future<void> showContextSwitcherSheet(
  BuildContext context,
  WidgetRef ref, {
  bool writableOnly = false,
}) async {
  final _ContextChoice? choice = await showModalBottomSheet<_ContextChoice>(
    context: context,
    showDragHandle: true,
    builder: (BuildContext sheetContext) => _ContextSheet(writableOnly: writableOnly),
  );
  if (choice == null || !context.mounted) {
    return;
  }
  if (choice.action == 'groups') {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (BuildContext _) => const GroupsScreen()),
    );
    return;
  }
  if (choice.action == 'create') {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (BuildContext _) => const CreateFamilyScreen()),
    );
    return;
  }
  if (choice.action == 'join') {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (BuildContext _) => const JoinQrScreen()),
    );
    return;
  }
  if (choice.action == 'paste') {
    await pasteInviteLinkFlow(context);
    return;
  }
  if (choice.action == 'import') {
    await startImportFlow(context, ref);
    return;
  }
  if (choice.value != null) {
    final TasteMemoryRepository repo = ref.read(repositoryProvider);
    await repo.setActiveGroup(choice.value!.groupId);
    ref.read(spaceSelectionProvider.notifier).select(Space.group);
    return;
  }
  // Personal choice (value == null, action == null).
  ref.read(spaceSelectionProvider.notifier).select(Space.personal);
}

bool _isGroupArchived(GroupManifest group, AuthorProfile? me) {
  final GroupMember? mine = me == null ? null : group.memberById(me.id);
  return mine == null || mine.leftAt != null;
}

bool _isGroupWritable(GroupManifest group, AuthorProfile? me) {
  final GroupMember? mine = me == null ? null : group.memberById(me.id);
  return mine != null && mine.leftAt == null && mine.role != MemberRole.viewer;
}

class _ContextSheet extends ConsumerWidget {
  const _ContextSheet({this.writableOnly = false});

  final bool writableOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final Space space = ref.watch(activeSpaceProvider);
    final List<GroupManifest> groups = ref.watch(manifestsProvider);
    final AuthorProfile? me = ref.watch(myProfileProvider);
    final String? activeId = ref.watch(activeGroupIdProvider);
    final List<GroupManifest> activeGroups = groups
        .where(
          (GroupManifest g) =>
              writableOnly ? _isGroupWritable(g, me) : !_isGroupArchived(g, me),
        )
        .toList();
    final List<GroupManifest> archivedGroups = writableOnly
        ? const <GroupManifest>[]
        : groups.where((GroupManifest g) => _isGroupArchived(g, me)).toList();

    Widget groupTile(GroupManifest g, {required bool archived}) {
      final bool selected = space == Space.group && activeId == g.groupId;
      final String members = '${l10n.groupMembersTitle}: ${g.visibleMemberCount}';
      return ListTile(
        leading: Opacity(
          opacity: archived ? 0.5 : 1,
          child: ProfileAvatar(emoji: g.emoji, avatar: g.avatar, size: 36),
        ),
        title: Text(
          g.name,
          overflow: TextOverflow.ellipsis,
          style: archived ? TextStyle(color: theme.colorScheme.onSurfaceVariant) : null,
        ),
        subtitle: Text(
          archived ? '$members · ${l10n.groupLeftReadOnlyBadge}' : members,
          style: archived ? TextStyle(color: theme.colorScheme.onSurfaceVariant) : null,
        ),
        selected: selected,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (archived)
              Icon(Icons.lock_outline, size: 18, color: theme.colorScheme.onSurfaceVariant),
            if (selected) const Icon(Icons.check),
          ],
        ),
        onTap: () => Navigator.of(context).pop(_ContextChoice.group(g)),
      );
    }

    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              l10n.contextSwitchTitle,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: Text(l10n.spacePersonal),
            selected: space == Space.personal,
            trailing: space == Space.personal ? const Icon(Icons.check) : null,
            onTap: () => Navigator.of(context).pop(const _ContextChoice.personal()),
          ),
          for (final GroupManifest g in activeGroups) groupTile(g, archived: false),
          if (archivedGroups.isNotEmpty) ...<Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                l10n.groupArchiveSection,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            for (final GroupManifest g in archivedGroups) groupTile(g, archived: true),
          ],
          if (!writableOnly) ...<Widget>[
            const Divider(),
            ListTile(
              leading: const Icon(Icons.groups_outlined),
              title: Text(l10n.groupsManageAction),
              onTap: () => Navigator.of(context).pop(const _ContextChoice.action('groups')),
            ),
            ListTile(
              leading: const Icon(Icons.group_add_outlined),
              title: Text(l10n.groupCreateAction),
              onTap: () => Navigator.of(context).pop(const _ContextChoice.action('create')),
            ),
            ListTile(
              leading: const Icon(Icons.qr_code_2),
              title: Text(l10n.groupJoinQrAction),
              onTap: () => Navigator.of(context).pop(const _ContextChoice.action('join')),
            ),
            ListTile(
              leading: const Icon(Icons.content_paste_go),
              title: Text(l10n.joinQrPasteAction),
              onTap: () => Navigator.of(context).pop(const _ContextChoice.action('paste')),
            ),
            ListTile(
              leading: const Icon(Icons.file_open_outlined),
              title: Text(l10n.groupImportAction),
              onTap: () => Navigator.of(context).pop(const _ContextChoice.action('import')),
            ),
          ],
        ],
      ),
    );
  }
}
