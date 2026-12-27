import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/barcode/code_resolver.dart';
import '../../core/files/file_transfer.dart';
import '../../core/providers.dart';
import '../../core/sync_core/invite.dart';
import '../../l10n/generated/app_localizations.dart';
import '../scanner/application/scanner_providers.dart';
import '../scanner/domain/scan_code.dart';
import '../shell/home_tab.dart';
import 'join_group_screen.dart';

/// Entry point for "Join by QR": scan the invite with the camera, pick a QR
/// image from the gallery, or open a saved invite file.
class JoinQrScreen extends ConsumerStatefulWidget {
  const JoinQrScreen({super.key});

  @override
  ConsumerState<JoinQrScreen> createState() => _JoinQrScreenState();
}

class _JoinQrScreenState extends ConsumerState<JoinQrScreen> {
  bool _busy = false;

  void _snack(String text) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _openJoin(Invite invite) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => JoinGroupScreen(invite: invite),
      ),
    );
  }

  Future<void> _pickImage() async {
    if (_busy) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    List<ScannedCode> codes = const <ScannedCode>[];
    String? path;
    try {
      path = await ref.read(galleryImagePickerProvider).pickFromGallery();
      if (path != null) {
        codes = await ref.read(imageCodeDecoderProvider).decodeImage(path);
      }
    } on Object {
      if (mounted) {
        _snack(l10n.scanImageFailed);
      }
      return;
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
    if (!mounted || path == null) {
      return;
    }
    if (codes.isEmpty) {
      _snack(l10n.scanImageNoCode);
      return;
    }
    for (final ScannedCode code in codes) {
      final ResolvedCode resolved = resolveBarcode(
        rawValue: code.value,
        format: code.format,
      );
      if (resolved is InviteQrCode) {
        await _openJoin(resolved.invite);
        return;
      }
    }
    _snack(l10n.joinQrNoInvite);
  }

  Future<void> _pickFile() async {
    if (_busy) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final PickedFile? file = await ref.read(fileTransferProvider).pickExportFile();
      if (!mounted || file == null) {
        return;
      }
      final Invite? invite = Invite.tryParse(
        utf8.decode(file.bytes, allowMalformed: true),
      );
      if (invite == null) {
        _snack(l10n.joinQrNotInviteFile);
        return;
      }
      await _openJoin(invite);
    } on Object {
      if (mounted) {
        _snack(l10n.joinQrNotInviteFile);
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _pasteLink() async {
    if (_busy) {
      return;
    }
    String clipboardText = '';
    try {
      final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
      clipboardText = data?.text ?? '';
    } on Object {
      clipboardText = '';
    }
    if (!mounted) {
      return;
    }
    final Invite? fromClipboard = Invite.tryParseText(clipboardText);
    if (fromClipboard != null) {
      await _openJoin(fromClipboard);
      return;
    }
    final Invite? invite = await showDialog<Invite>(
      context: context,
      builder: (BuildContext _) => _PasteInviteDialog(initialText: clipboardText),
    );
    if (invite != null && mounted) {
      await _openJoin(invite);
    }
  }

  void _scanWithCamera() {
    ref.read(scannerPurposeProvider.notifier).set(ScannerPurpose.invite);
    ref.read(homeTabProvider.notifier).select(HomeTab.scan);
    Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.joinQrTitle)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: <Widget>[
          Icon(Icons.qr_code_2, size: 72, color: theme.colorScheme.primary),
          const SizedBox(height: 16),
          Text(
            l10n.joinQrBody,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(height: 1.4),
          ),
          if (_busy) ...<Widget>[
            const SizedBox(height: 20),
            const Center(child: CircularProgressIndicator()),
            const SizedBox(height: 8),
            Text(
              l10n.joinQrDecoding,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _busy ? null : _pickImage,
            icon: const Icon(Icons.photo_library_outlined),
            label: Text(l10n.joinQrPickImage),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _busy ? null : _scanWithCamera,
            icon: const Icon(Icons.qr_code_scanner),
            label: Text(l10n.joinQrScanCamera),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _busy ? null : _pasteLink,
            icon: const Icon(Icons.content_paste_go),
            label: Text(l10n.joinQrPasteAction),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: _busy ? null : _pickFile,
            icon: const Icon(Icons.folder_open_outlined),
            label: Text(l10n.joinQrPickFile),
          ),
        ],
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
