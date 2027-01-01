// P13 – Sembol alanı
import 'package:flutter/services.dart';

/// Sembol alanı: küçük harf büyür, A–Z ve rakam dışı yazılmaz, 20 karakterde
/// durur. "i" harfi "I" olur; backend Türkçe harf kabul etmez (FR-MKT-10).
final List<TextInputFormatter> symbolInputFormatters = [
  TextInputFormatter.withFunction((oldValue, newValue) {
    final text = _clean(newValue.text);
    if (text == newValue.text) return newValue;
    // Silinen karakterler imlecin solundaysa imleç de o kadar geri gelir.
    final cursor = newValue.selection.end;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(
        offset: cursor < 0
            ? text.length
            : _clean(newValue.text.substring(0, cursor)).length,
      ),
    );
  }),
  LengthLimitingTextInputFormatter(20),
];

String _clean(String text) =>
    text.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');
