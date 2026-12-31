import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Chặn quá [max] code point: chỉ cắt phần vừa chèn (gõ, dán) trước con trỏ, giữ chữ sau con trỏ, không cắt đôi
/// emoji ghép. `LengthLimitingTextInputFormatter` đếm theo ký tự hiển thị
/// nên 300 emoji ghép vẫn lọt và máy chủ trả 422.
class CodePointLimit extends TextInputFormatter {
  const CodePointLimit(this.max);

  final int max;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text;
    if (text.runes.length <= max) return newValue;
    final cursor = newValue.selection.isValid ? newValue.selection.end : text.length;
    final after = text.substring(cursor);
    var room = max - after.runes.length;
    if (room < 0) return oldValue;
    final before = StringBuffer();
    for (final character in text.substring(0, cursor).characters) {
      room -= character.runes.length;
      if (room < 0) break;
      before.write(character);
    }
    return TextEditingValue(
      text: '$before$after',
      selection: TextSelection.collapsed(offset: before.length),
    );
  }
}
