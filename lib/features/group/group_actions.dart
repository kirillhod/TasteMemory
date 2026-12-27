import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/ui/confirm_dialog.dart';
import '../../l10n/generated/app_localizations.dart';

/// Leaves [manifest]'s group after confirmation; my local data stays.
Future<void> leaveGroupFlow(
  BuildContext context,
  WidgetRef ref,
  GroupManifest manifest,
) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final bool confirmed = await showConfirmDialog(
    context,
    title: l10n.groupLeaveTitle,
    body: l10n.groupLeaveBody,
    confirmLabel: l10n.groupLeaveConfirm,
  );
  if (!confirmed || !context.mounted) {
    return;
  }
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final String? activeGroupId = ref.read(activeGroupIdProvider);
  final Space activeSpace = ref.read(activeSpaceProvider);
  await ref.read(repositoryProvider).leaveGroup(groupId: manifest.groupId);
  // Leaving the group I am currently viewing must not strand me in its
  // read-only archive: switch to Personal, the archive stays in Groups.
  if (activeSpace == Space.group && activeGroupId == manifest.groupId) {
    ref.read(spaceSelectionProvider.notifier).select(Space.personal);
  }
  messenger.showSnackBar(SnackBar(content: Text(l10n.groupLeftDone)));
}

/// Rejoins [manifest]'s group, clearing the "left" badge.
Future<void> rejoinGroupFlow(
  BuildContext context,
  WidgetRef ref,
  GroupManifest manifest,
) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  await ref.read(repositoryProvider).rejoinGroup(groupId: manifest.groupId);
  messenger.showSnackBar(SnackBar(content: Text(l10n.groupRejoined)));
}

/// Removes [manifest]'s group from this device after confirmation.
Future<void> removeGroupFlow(
  BuildContext context,
  WidgetRef ref,
  GroupManifest manifest,
) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final bool confirmed = await showConfirmDialog(
    context,
    title: l10n.groupRemoveTitle,
    body: l10n.groupRemoveBody,
    confirmLabel: l10n.groupRemoveAction,
  );
  if (!confirmed || !context.mounted) {
    return;
  }
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  await ref.read(repositoryProvider).removeGroupFromDevice(manifest.groupId);
  messenger.showSnackBar(SnackBar(content: Text(l10n.groupRemoveDone)));
}
