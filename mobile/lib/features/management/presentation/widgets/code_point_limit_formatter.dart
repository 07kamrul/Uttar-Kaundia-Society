import 'package:flutter/services.dart';

/// Limits a text the way the server counts it. `maxLength` counts visible
/// letters, and one Bangla letter can be four code points.
class CodePointLimitFormatter extends TextInputFormatter {
  const CodePointLimitFormatter(this.max);

  final int max;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.runes.length <= max) return newValue;
    final text = String.fromCharCodes(newValue.text.runes.take(max));
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}
