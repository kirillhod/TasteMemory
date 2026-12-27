import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/models.dart';
import '../../../core/providers.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../group_actions.dart';

/// Persistent read-only notice for the active group context: shown when I left
/// the group or my role is viewer. Left members get "Return"/"Remove from
/// device" actions right here, so a limited group is never a silent mystery.
class ReadOnlyBanner extends ConsumerWidget {
  const ReadOnlyBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Space space = ref.watch(writeSpaceProvider);
    final GroupManifest? manifest = ref.watch(manifestProvider);
    final AuthorProfile? me = ref.watch(myProfileProvider);
    if (space != Space.group || manifest == null) {
      return const SizedBox.shrink();
    }
    final GroupMember? member = me == null ? null : manifest.memberById(me.id);
    final bool left = member?.leftAt != null;
    final bool removed = member?.removedAt != null;
    final bool viewer = member != null && member.role == MemberRole.viewer;
    if (!left && !viewer) {
      return const SizedBox.shrink();
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Card(
        margin: EdgeInsets.zero,
        color: theme.colorScheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(Icons.lock_outline, size: 20, color: theme.colorScheme.onErrorContainer),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      left
                          ? (removed
                              ? l10n.groupReadOnlyRemovedBanner
                              : l10n.groupReadOnlyLeftBanner)
                          : l10n.groupReadOnlyViewerBanner,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onErrorContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              if (left) ...<Widget>[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  alignment: WrapAlignment.end,
                  children: <Widget>[
                    if (!removed)
                      TextButton(
                        onPressed: () => unawaited(rejoinGroupFlow(context, ref, manifest)),
                        child: Text(l10n.groupRejoinAction),
                      ),
                    TextButton(
                      onPressed: () => unawaited(removeGroupFlow(context, ref, manifest)),
                      child: Text(l10n.groupRemoveAction),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
