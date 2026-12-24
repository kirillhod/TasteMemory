import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/tastememory_repository.dart';
import '../../core/files/file_transfer.dart';
import '../../core/providers.dart';
import '../../core/sync_core/export_format.dart';
import '../../l10n/generated/app_localizations.dart';
import 'import_preview_screen.dart';

/// User-facing text for a refused import (invariant 5: honest refusal).
String importProblemText(AppLocalizations l10n, ImportFormatException error) {
  return switch (error.problem) {
    ImportProblem.newerSchema => l10n.importNewer,
    ImportProblem.olderSchema => l10n.importOlder,
    ImportProblem.unsupportedFormat => l10n.importUnsupported,
    ImportProblem.brokenJson || ImportProblem.notAnObject => l10n.importBroken,
    ImportProblem.invalidData => l10n.importInvalid(error.message),
  };
}

Future<void> showImportErrorDialog(BuildContext context, ImportFormatException error) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (BuildContext ctx) => AlertDialog(
      title: Text(l10n.importFailedTitle),
      content: Text(importProblemText(l10n, error)),
      actions: <Widget>[
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(l10n.importOk),
        ),
      ],
    ),
  );
}

/// S6.8 import: SAF pick → full validation & dry-run preview → confirm → atomic
/// merge. A broken/newer/invalid file is refused before anything is written.
Future<void> startImportFlow(BuildContext context, WidgetRef ref) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final NavigatorState navigator = Navigator.of(context);

  final PickedTextFile? file;
  try {
    file = await ref.read(fileTransferProvider).pickTextFile();
  } on FormatException {
    // Not valid UTF-8 text: treat as a damaged export file.
    if (context.mounted) {
      await showImportErrorDialog(
        context,
        const ImportFormatException(ImportProblem.brokenJson, 'not UTF-8'),
      );
    }
    return;
  } on Object catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.importPickFailed(error.toString()))));
    return;
  }
  if (file == null) {
    return;
  }

  final ImportPreview preview;
  try {
    preview = await ref.read(repositoryProvider).previewImportSource(file.content);
  } on ImportFormatException catch (error) {
    if (context.mounted) {
      await showImportErrorDialog(context, error);
    }
    return;
  }

  await navigator.push(
    MaterialPageRoute<void>(
      builder: (BuildContext _) => ImportPreviewScreen(preview: preview, fileName: file!.name),
    ),
  );
}
