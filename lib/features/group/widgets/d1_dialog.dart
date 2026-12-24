import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';

/// D1 "Что увидят другие" — explicit consent shown both when creating a group
/// and (in Phase 2) when joining one. Returns `true` only after the owner ticks
/// the checkbox and confirms.
Future<bool?> showD1Dialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) => const _D1Dialog(),
  );
}

class _D1Dialog extends StatefulWidget {
  const _D1Dialog();

  @override
  State<_D1Dialog> createState() => _D1DialogState();
}

class _D1DialogState extends State<_D1Dialog> {
  bool _confirmed = false;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);

    return AlertDialog(
      title: Text(l10n.d1Title),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(l10n.d1Body, style: theme.textTheme.bodyMedium?.copyWith(height: 1.4)),
              const SizedBox(height: 8),
              CheckboxListTile(
                value: _confirmed,
                onChanged: (bool? value) => setState(() => _confirmed = value ?? false),
                title: Text(l10n.d1Check, style: theme.textTheme.bodyMedium),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                dense: true,
              ),
              Text(l10n.d1HintCheck, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _confirmed ? () => Navigator.of(context).pop(true) : null,
          child: Text(l10n.d1Confirm),
        ),
      ],
    );
  }
}
