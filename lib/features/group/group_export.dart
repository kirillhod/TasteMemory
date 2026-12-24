import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/sync_core/export_format.dart';
import '../../core/sync_core/invite.dart';
import '../../l10n/generated/app_localizations.dart';

String _two(int value) => value.toString().padLeft(2, '0');

String fileStamp(DateTime now) =>
    '${now.year}${_two(now.month)}${_two(now.day)}-${_two(now.hour)}${_two(now.minute)}';

/// S6.8 "Экспорт группы": family verdicts of all authors, never personal ones.
Future<void> exportGroupFlow(BuildContext context, WidgetRef ref) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  try {
    final ExportBundle bundle = await ref.read(repositoryProvider).buildGroupExportBundle();
    final String? saved = await ref.read(fileTransferProvider).exportText(
      fileName: 'tastememory-group-${fileStamp(DateTime.now())}.json',
      content: encodeExportBundle(bundle),
    );
    if (saved != null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.exportSaved(saved))));
    }
  } on Object catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailed(error.toString()))));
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
    messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailed(error.toString()))));
  }
}
