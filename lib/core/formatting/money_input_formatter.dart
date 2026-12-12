import 'package:flutter/services.dart';

final RegExp _nonDigit = RegExp(r'[^0-9]');
final RegExp _leadingZeros = RegExp(r'^0+(?=\d)');

String formatThousands(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

int? parseThousands(String value) {
  final digits = value.replaceAll(_nonDigit, '');
  return digits.isEmpty ? null : int.tryParse(digits);
}

String _group(String digits) {
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

class ThousandsSeparatorFormatter extends TextInputFormatter {
  const ThousandsSeparatorFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text;
    final digitsOnly = raw.replaceAll(_nonDigit, '');
    if (digitsOnly.isEmpty) {
      return const TextEditingValue(
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    final trimmed = digitsOnly.replaceFirst(_leadingZeros, '');
    final removed = digitsOnly.length - trimmed.length;
    final formatted = _group(trimmed);

    final rawCursor = newValue.selection.isValid
        ? newValue.selection.end.clamp(0, raw.length)
        : raw.length;
    final digitsBeforeRaw = raw.substring(0, rawCursor).replaceAll(
          _nonDigit,
          '',
        ).length;
    final digitsBefore = (digitsBeforeRaw - removed).clamp(0, trimmed.length);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(
        offset: _offsetAfterDigits(formatted, digitsBefore),
      ),
    );
  }

  int _offsetAfterDigits(String text, int digitCount) {
    if (digitCount <= 0) return 0;
    var seen = 0;
    for (var i = 0; i < text.length; i++) {
      if (text[i] != '.') {
        seen++;
        if (seen == digitCount) return i + 1;
      }
    }
    return text.length;
  }
}
