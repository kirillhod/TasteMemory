import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../files/photo_picker.dart';

/// Asks where a photo should come from: camera (take it on the spot) or the
/// system gallery. Returns `null` when dismissed.
Future<PhotoSource?> showPhotoSourceSheet(BuildContext context) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return showModalBottomSheet<PhotoSource>(
    context: context,
    builder: (BuildContext sheetContext) {
      final ThemeData theme = Theme.of(sheetContext);
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
              child: Text(
                l10n.photoSourceTitle,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            ListTile(
              leading: Icon(Icons.photo_camera_outlined, color: theme.colorScheme.primary),
              title: Text(l10n.photoSourceCamera),
              onTap: () => Navigator.of(sheetContext).pop(PhotoSource.camera),
            ),
            ListTile(
              leading: Icon(Icons.photo_library_outlined, color: theme.colorScheme.primary),
              title: Text(l10n.photoSourceGallery),
              onTap: () => Navigator.of(sheetContext).pop(PhotoSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
}
