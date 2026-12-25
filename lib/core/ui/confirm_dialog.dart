import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';

/// Shared destructive/generic confirmation dialog. Returns true only when the
/// user taps the confirm action.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  String? cancelLabel,
  IconData? icon,
  Color? confirmColor,
  TextStyle? bodyStyle,
}) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext ctx) => AlertDialog(
      icon: icon == null ? null : Icon(icon),
      title: Text(title),
      content: icon == null && bodyStyle == null
          ? Text(body)
          : SingleChildScrollView(child: Text(body, style: bodyStyle)),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(cancelLabel ?? l10n.cancel),
        ),
        FilledButton(
          style: confirmColor == null
              ? null
              : FilledButton.styleFrom(backgroundColor: confirmColor),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return confirmed == true;
}
