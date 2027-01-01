import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/gtin/gtin.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// Validated manual barcode entry: the digits as typed (needed to classify an
/// EAN-13 prefix-2 weight code before zero-padding) and the normalized GTIN-14.
class ManualCodeEntry {
  const ManualCodeEntry({required this.raw, required this.gtin14});

  final String raw;
  final String gtin14;
}

/// Asks for a barcode number when the camera cannot read the package.
///
/// Validates the GS1 check digit and returns the typed code plus its normalized
/// GTIN-14, or `null` if the owner cancels. This path never touches the camera,
/// so it also works when camera permission is denied (S0 / S2 / test case 12).
Future<ManualCodeEntry?> showManualCodeDialog(BuildContext context) {
  return showDialog<ManualCodeEntry>(
    context: context,
    builder: (BuildContext context) => const ManualCodeDialog(),
  );
}

class ManualCodeDialog extends StatefulWidget {
  const ManualCodeDialog({super.key});

  @override
  State<ManualCodeDialog> createState() => _ManualCodeDialogState();
}

class _ManualCodeDialogState extends State<ManualCodeDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _normalized;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {
      _normalized = isValidGtin(value) ? normalizeToGtin14(value) : null;
    });
  }

  void _submit() {
    final String? value = _normalized;
    if (value != null) {
      Navigator.of(context).pop(
        ManualCodeEntry(raw: _controller.text.trim(), gtin14: value),
      );
    }
  }

  String? _errorText(AppLocalizations l10n) {
    if (_controller.text.isEmpty) {
      return null;
    }
    return switch (validateGtin(_controller.text)) {
      null => null,
      GtinError.notDigits ||
      GtinError.unsupportedLength => l10n.manualEntryFormatError,
      GtinError.badCheckDigit => l10n.manualEntryChecksumError,
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? normalized = _normalized;

    return AlertDialog(
      title: Text(l10n.manualEntryTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        inputFormatters: <TextInputFormatter>[
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(14),
        ],
        decoration: InputDecoration(
          hintText: l10n.manualEntryHint,
          errorText: _errorText(l10n),
          helperText: normalized == null ? null : l10n.manualEntryValid(normalized),
          helperMaxLines: 2,
        ),
        onChanged: _onChanged,
        onSubmitted: (_) => _submit(),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: normalized == null ? null : _submit,
          child: Text(l10n.apply),
        ),
      ],
    );
  }
}
