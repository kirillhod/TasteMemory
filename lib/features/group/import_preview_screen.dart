import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/tastememory_repository.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/sync_core/export_format.dart';
import '../../l10n/generated/app_localizations.dart';
import 'import_flow.dart';

/// S6.8 preview: shows what the import will do before anything is written.
/// Confirmation runs the atomic merge; errors leave the database untouched.
class ImportPreviewScreen extends ConsumerStatefulWidget {
  const ImportPreviewScreen({
    super.key,
    required this.preview,
    required this.fileName,
    this.photos = const <String, Uint8List>{},
    this.onboarding = false,
  });

  final ImportPreview preview;
  final String fileName;

  /// Product photos from a "with photos" ZIP archive, keyed by SHA-256.
  final Map<String, Uint8List> photos;

  /// First-launch restore (ADR-048): creates the profile from the backup and
  /// imports its data atomically instead of importing into an existing profile.
  final bool onboarding;

  @override
  ConsumerState<ImportPreviewScreen> createState() => _ImportPreviewScreenState();
}

class _ImportPreviewScreenState extends ConsumerState<ImportPreviewScreen> {
  bool _busy = false;

  Future<void> _import() async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    try {
      final TasteMemoryRepository repo = ref.read(repositoryProvider);
      final ImportResult result = widget.onboarding
          ? await repo.completeOnboardingWithPersonalBackup(
              widget.preview.bundle,
              photos: widget.photos,
            )
          : await repo.importBundle(
              widget.preview.bundle,
              photos: widget.photos,
            );
      if (!mounted) {
        return;
      }
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext ctx) => AlertDialog(
          title: Text(l10n.importDoneTitle),
          content: Text(
            l10n.importDoneBody(
              result.productsAdded,
              result.verdictsAdded,
              result.verdictsUpdated,
              result.authorsAdded,
            ),
          ),
          actions: <Widget>[
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.importOk),
            ),
          ],
        ),
      );
      navigator.popUntil((Route<dynamic> route) => route.isFirst);
    } on ImportFormatException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _busy = false);
      await showImportErrorDialog(context, error);
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() => _busy = false);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.importInvalid(l10n.importIssueGeneric))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ImportPreview preview = widget.preview;
    final ExportBundle bundle = preview.bundle;
    final int shoppingListsChanged =
        preview.newShoppingLists + preview.updatedShoppingLists;
    final int shoppingItemsChanged =
        preview.newShoppingItems + preview.updatedShoppingItems;
    final bool hasChanges =
        preview.newProducts +
            preview.updatedProducts +
            preview.newVerdicts +
            preview.updatedVerdicts +
            preview.newAuthors +
            preview.changedAliases +
            shoppingListsChanged +
            shoppingItemsChanged >
        0;
    final bool nothingToDo = !widget.onboarding &&
        !hasChanges &&
        !preview.createsGroup &&
        !preview.mergesForeignGroup;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.importPreviewTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text(widget.fileName, style: theme.textTheme.bodySmall),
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
                      Icon(
                        preview.isGroup ? Icons.group_outlined : Icons.lock_outline,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          preview.isGroup
                              ? l10n.importPreviewKindGroup(bundle.manifest?.name ?? '')
                              : l10n.importPreviewKindPersonal,
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  if (preview.createsGroup && bundle.manifest != null) ...<Widget>[
                    const SizedBox(height: 10),
                    Text(l10n.importPreviewNewGroup(bundle.manifest!.name)),
                  ],
                  if (preview.mergesForeignGroup && bundle.manifest != null) ...<Widget>[
                    const SizedBox(height: 10),
                    Text(l10n.importPreviewForeign(bundle.manifest!.name)),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    l10n.importPreviewCounts(
                      preview.newProducts,
                      preview.newVerdicts,
                      preview.updatedVerdicts,
                      preview.newAuthors,
                    ),
                  ),
                  if (preview.unchangedVerdicts > 0) ...<Widget>[
                    const SizedBox(height: 6),
                    Text(
                      l10n.importPreviewUnchanged(preview.unchangedVerdicts),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  if (shoppingListsChanged + shoppingItemsChanged > 0) ...<Widget>[
                    const SizedBox(height: 6),
                    Text(
                      l10n.importPreviewShoppingLists(
                        shoppingListsChanged,
                        shoppingItemsChanged,
                      ),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  if (widget.photos.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 6),
                    Text(
                      l10n.importPreviewPhotos(widget.photos.length),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  if (nothingToDo) ...<Widget>[
                    const SizedBox(height: 10),
                    Text(
                      l10n.importNoChanges,
                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _busy || nothingToDo ? null : _import,
            icon: const Icon(Icons.merge_type),
            label: Text(l10n.importPreviewConfirm),
          ),
          const SizedBox(height: 12),
          Text(l10n.importPreviewNote, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
