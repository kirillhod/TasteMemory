import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/setting_keys.dart';
import '../../core/data/tastememory_repository.dart';
import '../../core/files/file_stamp.dart';
import '../../core/files/file_transfer.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/sync_core/export_format.dart';
import '../../core/sync_core/photo_archive.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../core/ui/app_error.dart';

/// Personal backup export (ADR-046): JSON metadata or a complete ZIP with
/// product photos. On success records `last_personal_backup_at` so the backup
/// reminder resets; returns the saved file name or `null` when cancelled.
Future<String?> backupPersonalFlow(
  BuildContext context,
  WidgetRef ref, {
  required bool withPhotos,
}) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  try {
    final TasteMemoryRepository repo = ref.read(repositoryProvider);
    final ExportBundle bundle = await repo.buildPersonalBackupBundle();
    final FileTransfer transfer = ref.read(fileTransferProvider);
    final String stamp = fileStamp(DateTime.now());
    final String? saved;
    if (withPhotos) {
      final Map<String, Uint8List> photos = repo.collectPhotoBytes(bundle.products);
      final Uint8List bytes = encodeExportZip(bundle, photos);
      saved = await transfer.exportBytes(
        fileName: 'tastememory-personal-backup-$stamp-with-photos.zip',
        bytes: bytes,
        mimeType: 'application/zip',
      );
    } else {
      saved = await transfer.exportText(
        fileName: 'tastememory-personal-backup-$stamp.json',
        content: encodeExportBundle(bundle),
      );
    }
    if (saved == null) {
      return null;
    }
    await repo.setSetting(
      SettingKeys.lastPersonalBackupAt,
      DateTime.now().toUtc().toIso8601String(),
    );
    messenger.showSnackBar(SnackBar(content: Text(l10n.settingsBackupSaved(saved))));
    return saved;
  } on Object catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailed(appErrorMessage(l10n, error)))));
    return null;
  }
}
