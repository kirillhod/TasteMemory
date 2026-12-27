import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/sync_core/invite.dart';
import '../../l10n/generated/app_localizations.dart';
import 'join_group_screen.dart';

/// Reads the clipboard, extracts an invite link from a shared message, or asks
/// the user to paste/edit it manually; then opens the join-group screen.
Future<void> pasteInviteLinkFlow(BuildContext context) async {
  final NavigatorState navigator = Navigator.of(context);
  String clipboardText = '';
  try {
    final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    clipboardText = data?.text ?? '';
  } on Object {
    clipboardText = '';
  }
  if (!context.mounted) {
    return;
  }
  Invite? invite = Invite.tryParseText(clipboardText);
  invite ??= await showDialog<Invite>(
    context: context,
    builder: (BuildContext _) => _PasteInviteDialog(initialText: clipboardText),
  );
  final Invite? chosen = invite;
  if (chosen != null && context.mounted) {
    await navigator.push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => JoinGroupScreen(invite: chosen),
      ),
    );
  }
}

class _PasteInviteDialog extends StatefulWidget {
  const _PasteInviteDialog({required this.initialText});

  final String initialText;

  @override
  State<_PasteInviteDialog> createState() => _PasteInviteDialogState();
}

class _PasteInviteDialogState extends State<_PasteInviteDialog> {
  late final TextEditingController _controller;
  bool _invalid = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final Invite? invite = Invite.tryParseText(_controller.text);
    if (invite == null) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.of(context).pop(invite);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.joinQrPasteTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        minLines: 2,
        maxLines: 5,
        onChanged: (_) {
          if (_invalid) {
            setState(() => _invalid = false);
          }
        },
        decoration: InputDecoration(
          hintText: l10n.joinQrPasteHint,
          errorText: _invalid ? l10n.joinQrNotInviteLink : null,
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(l10n.joinQrPasteOpen),
        ),
      ],
    );
  }
}
