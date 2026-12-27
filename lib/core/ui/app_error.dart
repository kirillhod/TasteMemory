import 'dart:io';

import '../../l10n/generated/app_localizations.dart';
import '../sync_core/lan_sync.dart';

/// User-facing text for a caught error. Raw exception details are never shown.
String appErrorMessage(AppLocalizations l10n, Object error) {
  if (error is LanSyncException) {
    return l10n.errorNetwork;
  }
  if (error is FileSystemException) {
    return l10n.errorFileAccess;
  }
  return l10n.errorGeneric;
}
