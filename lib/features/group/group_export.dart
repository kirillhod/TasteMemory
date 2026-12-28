import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/tastememory_repository.dart';
import '../../core/files/export_file_name.dart';
import '../../core/files/file_stamp.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/sync_core/export_format.dart';
import '../../core/sync_core/invite.dart';
import '../../core/sync_core/photo_archive.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../core/ui/app_error.dart';

/// S6.8 "Экспорт группы": family verdicts of all authors, never personal ones.
Future<void> exportGroupFlow(BuildContext context, WidgetRef ref) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  try {
    final ExportBundle bundle = await ref.read(repositoryProvider).buildGroupExportBundle();
    final String? saved = await ref.read(fileTransferProvider).exportText(
      fileName: groupExportFileName(
        groupName: bundle.manifest?.name ?? '',
        now: DateTime.now(),
      ),
      content: encodeExportBundle(bundle),
    );
    if (saved != null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.exportSaved(saved))));
    }
  } on Object catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailed(appErrorMessage(l10n, error)))));
  }
}

/// S6.8 "Экспорт группы с фото": one ZIP with the same JSON bundle plus
/// content-addressed product photos (`photos/<sha256>.webp`) for remote sharing.
Future<void> exportGroupWithPhotosFlow(BuildContext context, WidgetRef ref) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  try {
    final TasteMemoryRepository repo = ref.read(repositoryProvider);
    final ExportBundle bundle = await repo.buildGroupExportBundle();
    final Map<String, Uint8List> photos = repo.collectPhotoBytes(bundle.products);
    final Uint8List bytes = encodeExportZip(bundle, photos);
    final String? saved = await ref.read(fileTransferProvider).exportBytes(
      fileName: groupExportFileName(
        groupName: bundle.manifest?.name ?? '',
        now: DateTime.now(),
        withPhotos: true,
      ),
      bytes: bytes,
      mimeType: 'application/zip',
    );
    if (saved != null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.exportSaved(saved))));
    }
  } on Object catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailed(appErrorMessage(l10n, error)))));
  }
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
