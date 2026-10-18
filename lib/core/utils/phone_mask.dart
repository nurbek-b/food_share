import 'package:flutter/services.dart';

/// Formats the 9 local digits of a Kyrgyz number as "(555) 12 34 56".
/// The "+996" prefix is shown separately by the field.
class PhoneMaskFormatter extends TextInputFormatter {
  const PhoneMaskFormatter();

  static const maxDigits = 9;

  static String format(String input) {
    var digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.length > maxDigits) digits = digits.substring(0, maxDigits);
    final b = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 0) b.write('(');
      b.write(digits[i]);
      if (i == 2) b.write(') ');
      if (i == 4 || i == 6) b.write(' ');
    }
    return b.toString().trimRight();
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    // Backspace over a separator would otherwise do nothing: drop the digit
    // in front of it instead.
    if (newValue.text.length < oldValue.text.length &&
        digits.length == oldValue.text.replaceAll(RegExp(r'\D'), '').length) {
      digits = digits.isEmpty ? '' : digits.substring(0, digits.length - 1);
    }
    final text = format(digits);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
