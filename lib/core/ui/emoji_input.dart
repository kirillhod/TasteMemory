import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Default fallback avatar emoji.
const String kDefaultEmoji = '🙂';

/// Keeps exactly one user-perceived emoji/character (grapheme cluster).
/// Composite emoji such as 👨‍👩‍👧‍👦 or flags count as one cluster.
String normalizeEmoji(String? value, {String fallback = kDefaultEmoji}) {
  final String trimmed = value?.trim() ?? '';
  if (trimmed.isEmpty) {
    return fallback;
  }
  return trimmed.characters.take(1).toString();
}

/// Input formatter that limits free text to a single emoji/grapheme cluster.
class SingleEmojiInputFormatter extends TextInputFormatter {
  const SingleEmojiInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String text = newValue.text;
    if (text.isEmpty || text.characters.length <= 1) {
      return newValue;
    }
    final String single = text.characters.take(1).toString();
    return newValue.copyWith(
      text: single,
      selection: TextSelection.collapsed(offset: single.length),
      composing: TextRange.empty,
    );
  }
}
