import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/ui/app_error.dart';
import '../../core/ui/data_state_view.dart';
import '../../core/ui/readable_width.dart';
import '../../l10n/generated/app_localizations.dart';
import 'widgets/group_profile_editor.dart';

/// Edit group profile: name, emoji fallback and optional photo avatar. Uses the
/// shared group-profile editor also embedded in Settings.
class GroupProfileScreen extends ConsumerStatefulWidget {
  const GroupProfileScreen({super.key, required this.groupId});

  final String groupId;

  @override
  ConsumerState<GroupProfileScreen> createState() => _GroupProfileScreenState();
}

class _GroupProfileScreenState extends ConsumerState<GroupProfileScreen> {
  final GroupProfileEditorController _editor = GroupProfileEditorController();

  @override
  void initState() {
    super.initState();
    _editor.addListener(_onChanged);
  }

  @override
  void dispose() {
    _editor
      ..removeListener(_onChanged)
      ..dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _showMessage(String text) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _save(GroupManifest manifest) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    await _editor.save(
      repo: ref.read(repositoryProvider),
      manifest: manifest,
      successMessage: l10n.groupProfileSaved,
      showMessage: _showMessage,
      errorMessage: (Object error) => appErrorMessage(l10n, error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<Map<String, String>> settingsAsync = ref.watch(
      settingsProvider,
    );
    if (firstAsyncError(<AsyncValue<dynamic>>[settingsAsync]) != null ||
        isAsyncLoading(<AsyncValue<dynamic>>[settingsAsync])) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.groupProfileTitle)),
        body: DataStateView(
          loading: isAsyncLoading(<AsyncValue<dynamic>>[settingsAsync]),
          error: firstAsyncError(<AsyncValue<dynamic>>[settingsAsync]),
          onRetry: () => ref.invalidate(settingsProvider),
          child: const SizedBox.shrink(),
        ),
      );
    }
    final List<GroupManifest> groups = ref.watch(manifestsProvider);
    GroupManifest? manifest;
    for (final GroupManifest candidate in groups) {
      if (candidate.groupId == widget.groupId) {
        manifest = candidate;
        break;
      }
    }
    if (manifest == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.groupProfileTitle)),
        body: Center(child: Text(l10n.groupNotFound)),
      );
    }
    final GroupManifest group = manifest;
    _editor.seed(group);
    final bool dirty = _editor.isDirty(group);
    final AuthorProfile? me = ref.watch(myProfileProvider);
    final bool canWrite = canWriteGroupData(group, me);
    return PopScope(
      canPop: _editor.allowPop || !dirty,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) {
          unawaited(
            _editor.confirmDiscard(context: context, l10n: l10n),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.groupProfileTitle)),
        body: ReadableWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (!canWrite)
                  GroupProfileSummary(manifest: group)
                else ...<Widget>[
                  GroupProfileFields(
                    controller: _editor,
                    groupId: group.groupId,
                    showNote: true,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _editor.busy || !dirty
                        ? null
                        : () => _save(group),
                    icon: const Icon(Icons.check),
                    label: Text(l10n.settingsSaveGroup),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
