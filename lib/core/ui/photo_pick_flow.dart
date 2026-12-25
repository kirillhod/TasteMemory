import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../files/photo_picker.dart';
import '../providers.dart';
import 'photo_source_sheet.dart';

/// Shows the camera/gallery sheet and returns a compressed product photo path,
/// or null when cancelled/failed (a localized error snackbar is shown on error).
Future<String?> pickProductPhotoFlow(BuildContext context, WidgetRef ref) async {
  final PhotoSource? source = await showPhotoSourceSheet(context);
  if (source == null || !context.mounted) {
    return null;
  }
  return pickProductPhotoFromSource(context, ref, source);
}

/// Picks a compressed product photo from an already chosen [source].
Future<String?> pickProductPhotoFromSource(
  BuildContext context,
  WidgetRef ref,
  PhotoSource source,
) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  try {
    return await ref.read(photoPickerProvider).pickAndCompress(source: source);
  } on Object {
    if (context.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.manualPhotoFailed)));
    }
    return null;
  }
}
