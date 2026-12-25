import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/ui/emoji_input.dart';

void main() {
  test('normalizeEmoji keeps one grapheme cluster and falls back when empty', () {
    expect(normalizeEmoji(null), '🙂');
    expect(normalizeEmoji('   '), '🙂');
    expect(normalizeEmoji('😀'), '😀');
    expect(normalizeEmoji('  😀😀  '), '😀');
    expect(normalizeEmoji('привет'), 'п');
    // Composite emoji sequences are a single grapheme cluster.
    expect(normalizeEmoji('👨‍👩‍👧‍👦abc'), '👨‍👩‍👧‍👦');
    expect(normalizeEmoji('🇷🇺🇷🇺'), '🇷🇺');
  });

  test('SingleEmojiInputFormatter limits input to one grapheme cluster', () {
    const SingleEmojiInputFormatter formatter = SingleEmojiInputFormatter();
    TextEditingValue format(String text) => formatter.formatEditUpdate(
      TextEditingValue.empty,
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      ),
    );

    expect(format('').text, '');
    expect(format('😀').text, '😀');
    expect(format('👨‍👩‍👧‍👦').text, '👨‍👩‍👧‍👦');
    final TextEditingValue tooLong = format('😀😀');
    expect(tooLong.text, '😀');
    expect(tooLong.selection.baseOffset, '😀'.length);
    expect(format('текст').text, 'т');
  });
}
