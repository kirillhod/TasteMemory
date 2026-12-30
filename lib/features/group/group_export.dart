import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/tastememory_repository.dart';
import '../../core/files/export_file_name.dart';
import '../../core/files/file_stamp.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/sync_core/export_format.dart';
import '../../core/sync_core/invite.dart';
import '../../core/sync_core/photo_archive.dart';
import '../../core/ui/app_error.dart';
import '../../core/ui/confirm_dialog.dart';
import '../../l10n/generated/app_localizations.dart';

/// S6.8 primary group action: a complete ZIP (JSON + product photos) sent
/// through the Android share sheet. Never includes personal data (ADR-086).
Future<void> shareGroupFlow(BuildContext context, WidgetRef ref) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  try {
    final TasteMemoryRepository repo = ref.read(repositoryProvider);
    final ExportBundle bundle = await repo.buildGroupExportBundle();
    final Map<String, Uint8List> photos = repo.collectPhotoBytes(bundle.products);
    final String name = bundle.manifest?.name ?? l10n.spaceGroup;
    final int estimatedBytes =
        utf8.encode(encodeExportBundle(bundle)).length +
        photos.values.fold<int>(0, (int sum, Uint8List bytes) => sum + bytes.length);
    if (!context.mounted) {
      return;
    }
    final bool confirmed = await showConfirmDialog(
      context,
      title: l10n.groupShareConfirmTitle(name),
      body: l10n.groupShareConfirmBody(_formatSize(l10n, estimatedBytes)),
      confirmLabel: l10n.groupShareConfirm,
      icon: Icons.share_outlined,
    );
    if (!confirmed || !context.mounted) {
      return;
    }
    final Uint8List bytes = encodeExportZip(bundle, photos);
    await ref.read(shareGatewayProvider).shareFile(
      fileName: groupExportFileName(
        groupName: bundle.manifest?.name ?? '',
        now: DateTime.now(),
        withPhotos: true,
      ),
      bytes: bytes,
      mimeType: 'application/zip',
      subject: l10n.groupShareSubject(name),
    );
  } on Object {
    messenger.showSnackBar(SnackBar(content: Text(l10n.groupShareFailed)));
  }
}

/// S6.8 secondary action: save a complete ZIP or a compact data-only JSON via
/// SAF. Sharing is always the photo ZIP; JSON stays available for backups and
/// small transfers (ADR-086).
Future<void> openGroupSaveMenu(BuildContext context, WidgetRef ref) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final String? choice = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      final ThemeData theme = Theme.of(sheetContext);
      return SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                l10n.groupSaveAction,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            ListTile(
              leading: Icon(Icons.photo_library_outlined, color: theme.colorScheme.primary),
              title: Text(l10n.groupSaveWithPhotosAction),
              subtitle: Text(l10n.groupSaveWithPhotosHint),
              onTap: () => Navigator.of(sheetContext).pop('zip'),
            ),
            ListTile(
              leading: Icon(Icons.data_object, color: theme.colorScheme.primary),
              title: Text(l10n.groupSaveDataOnlyAction),
              subtitle: Text(l10n.groupSaveDataOnlyHint),
              onTap: () => Navigator.of(sheetContext).pop('json'),
            ),
          ],
        ),
      );
    },
  );
  if (choice == null || !context.mounted) {
    return;
  }
  await saveGroupFlow(context, ref, withPhotos: choice == 'zip');
}

/// S6.8 "Сохранить в файлы": group verdicts of all authors, never personal ones.
Future<void> saveGroupFlow(
  BuildContext context,
  WidgetRef ref, {
  required bool withPhotos,
}) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  try {
    final TasteMemoryRepository repo = ref.read(repositoryProvider);
    final ExportBundle bundle = await repo.buildGroupExportBundle();
    final String? saved;
    if (withPhotos) {
      final Map<String, Uint8List> photos = repo.collectPhotoBytes(bundle.products);
      final Uint8List bytes = encodeExportZip(bundle, photos);
      saved = await ref.read(fileTransferProvider).exportBytes(
        fileName: groupExportFileName(
          groupName: bundle.manifest?.name ?? '',
          now: DateTime.now(),
          withPhotos: true,
        ),
        bytes: bytes,
        mimeType: 'application/zip',
      );
    } else {
      saved = await ref.read(fileTransferProvider).exportText(
        fileName: groupExportFileName(
          groupName: bundle.manifest?.name ?? '',
          now: DateTime.now(),
        ),
        content: encodeExportBundle(bundle),
      );
    }
    if (saved != null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.exportSaved(saved))));
    }
  } on Object catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailed(appErrorMessage(l10n, error)))));
  }
}

String _formatSize(AppLocalizations l10n, int bytes) {
  const int mb = 1024 * 1024;
  if (bytes >= mb) {
    final String value = NumberFormat('#,##0.0', l10n.localeName).format(bytes / mb);
    return l10n.fileSizeMb(value);
  }
  final int kb = math.max(1, (bytes / 1024).ceil());
  final String value = NumberFormat('#,##0', l10n.localeName).format(kb);
  return l10n.fileSizeKb(value);
}

/// Opens the system share sheet with the clickable HTTPS invite link (ADR-081).
Future<void> shareInviteFlow(BuildContext context, WidgetRef ref, GroupManifest manifest) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final String link = Invite.fromManifest(manifest).toWebUri().toString();
  try {
    await ref.read(shareGatewayProvider).shareText(
      text: l10n.inviteShareText(manifest.name, link),
      subject: l10n.inviteTitle,
    );
  } on Object {
    if (context.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.inviteShareFailed)));
    }
  }
}

/// S6.2 file fallback of the QR invite (open JSON, group id + open key).
Future<void> exportInviteFlow(BuildContext context, WidgetRef ref, GroupManifest manifest) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  try {
    final Invite invite = Invite.fromManifest(manifest);
    final String? saved = await ref.read(fileTransferProvider).exportText(
      fileName: 'tastememory-invite-${fileStamp(DateTime.now())}.json',
      content: const JsonEncoder.withIndent('  ').convert(invite.toJson()),
    );
    if (saved != null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.inviteSaved(saved))));
    }
  } on Object catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailed(appErrorMessage(l10n, error)))));
  }
}
