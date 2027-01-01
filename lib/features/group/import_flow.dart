import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/tastememory_repository.dart';
import '../../core/files/file_transfer.dart';
import '../../core/providers.dart';
import '../../core/sync_core/export_format.dart';
import '../../core/sync_core/photo_archive.dart';
import '../../l10n/generated/app_localizations.dart';
import 'import_preview_screen.dart';
import '../../core/ui/app_error.dart';

/// User-facing text for a refused import (invariant 5: honest refusal).
String importProblemText(AppLocalizations l10n, ImportFormatException error) {
  return switch (error.problem) {
    ImportProblem.newerSchema => l10n.importNewer,
    ImportProblem.olderSchema => l10n.importOlder,
    ImportProblem.unsupportedFormat => l10n.importUnsupported,
    ImportProblem.brokenJson || ImportProblem.notAnObject => l10n.importBroken,
    ImportProblem.invalidData => l10n.importInvalid(_importIssueText(l10n, error.issue)),
  };
}

String _importIssueText(AppLocalizations l10n, ImportIssue? issue) {
  return switch (issue) {
    ImportIssue.missingSchemaVersion => l10n.importIssueMissingSchema,
    ImportIssue.parseFailed => l10n.importIssueParseFailed,
    ImportIssue.incompatibleSchema => l10n.importIssueIncompatibleSchema,
    ImportIssue.groupMissingManifest => l10n.importIssueGroupMissingManifest,
    ImportIssue.groupHasPersonalVerdicts => l10n.importIssueGroupHasPersonal,
    ImportIssue.personalBackupHasManifest => l10n.importIssuePersonalHasManifest,
    ImportIssue.personalBackupHasGroupVerdicts => l10n.importIssuePersonalHasGroup,
    ImportIssue.personalBackupIdentityWithGroups => l10n.importIssuePersonalIdentityWithGroups,
    ImportIssue.productMissingIdentity => l10n.importIssueProductIdentity,
    ImportIssue.productInvalidGtin => l10n.importIssueProductGtin,
    ImportIssue.productInvalidPhotoHash => l10n.importIssueProductPhotoHash,
    ImportIssue.avatarInvalid => l10n.importIssueAvatarInvalid,
    ImportIssue.duplicateProduct => l10n.importIssueDuplicateProduct,
    ImportIssue.authorMissingIdentity => l10n.importIssueAuthorIdentity,
    ImportIssue.duplicateAuthor => l10n.importIssueDuplicateAuthor,
    ImportIssue.manifestIncomplete => l10n.importIssueManifestIncomplete,
    ImportIssue.memberMissingIdentity => l10n.importIssueMemberIdentity,
    ImportIssue.duplicateMember => l10n.importIssueDuplicateMember,
    ImportIssue.verdictMissingIdentity => l10n.importIssueVerdictIdentity,
    ImportIssue.verdictInvalidVersion => l10n.importIssueVerdictVersion,
    ImportIssue.verdictInvalidStars => l10n.importIssueVerdictStars,
    ImportIssue.verdictUnknownAuthor => l10n.importIssueVerdictUnknownAuthor,
    ImportIssue.verdictMissingProduct => l10n.importIssueVerdictMissingProduct,
    ImportIssue.verdictAuthorNotInManifest => l10n.importIssueVerdictAuthorNotMember,
    ImportIssue.duplicateVerdict => l10n.importIssueDuplicateVerdict,
    ImportIssue.aliasEmptyCode => l10n.importIssueAliasEmpty,
    ImportIssue.aliasMissingProduct => l10n.importIssueAliasMissingProduct,
    ImportIssue.duplicateAlias => l10n.importIssueDuplicateAlias,
    ImportIssue.archivePhotoHashMismatch => l10n.importIssueArchivePhotoHash,
    ImportIssue.groupHasPersonalShoppingLists => l10n.importIssueGroupHasPersonalLists,
    ImportIssue.personalBackupHasShoppingLists => l10n.importIssuePersonalHasLists,
    ImportIssue.shoppingListWrongGroup => l10n.importIssueShoppingListWrongGroup,
    ImportIssue.shoppingListMissingIdentity => l10n.importIssueShoppingListIdentity,
    ImportIssue.shoppingListInvalidVersion => l10n.importIssueShoppingListVersion,
    ImportIssue.duplicateShoppingList => l10n.importIssueDuplicateShoppingList,
    ImportIssue.shoppingItemMissingIdentity => l10n.importIssueShoppingItemIdentity,
    ImportIssue.shoppingItemMissingList => l10n.importIssueShoppingItemMissingList,
    ImportIssue.shoppingItemMissingProduct => l10n.importIssueShoppingItemMissingProduct,
    ImportIssue.shoppingItemInvalidQty => l10n.importIssueShoppingItemQty,
    ImportIssue.shoppingItemInvalidVersion => l10n.importIssueShoppingItemVersion,
    ImportIssue.duplicateShoppingItem => l10n.importIssueDuplicateShoppingItem,
    null => l10n.importIssueGeneric,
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

  final PickedFile? file;
  try {
    file = await ref.read(fileTransferProvider).pickExportFile();
  } on Object catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.importPickFailed(appErrorMessage(l10n, error)))));
    return;
  }
  if (file == null || !context.mounted) {
    return;
  }
  await startImportBytesFlow(context, ref, name: file.name, bytes: file.bytes);
}

/// Shared import path for a picked or externally opened ("Open with") export
/// file: decode + validate + dry-run preview before any write (ADR-045).
Future<void> startImportBytesFlow(
  BuildContext context,
  WidgetRef ref, {
  required String name,
  required Uint8List bytes,
}) async {
  final NavigatorState navigator = Navigator.of(context);
  // Plain JSON export or a "with photos" ZIP (auto-detected by magic bytes).
  final DecodedExportArchive decoded;
  try {
    decoded = decodeExportBytes(bytes);
  } on ImportFormatException catch (error) {
    if (context.mounted) {
      await showImportErrorDialog(context, error);
    }
    return;
  }

  final ImportPreview preview;
  try {
    preview = await ref.read(repositoryProvider).previewImportBundle(decoded.bundle);
  } on ImportFormatException catch (error) {
    if (context.mounted) {
      await showImportErrorDialog(context, error);
    }
    return;
  }

  if (!context.mounted) {
    return;
  }
  await navigator.push(
    MaterialPageRoute<void>(
      builder: (BuildContext _) => ImportPreviewScreen(
        preview: preview,
        fileName: name,
        photos: decoded.photos,
      ),
    ),
  );
}
