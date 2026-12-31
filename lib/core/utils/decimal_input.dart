// P07 – Ondalık sayı alanı
import 'package:flutter/services.dart';

/// Ondalık alana sadece rakam ve tek virgül yazdırır. Nokta yazılınca virgül
/// olur, çünkü bazı klavyelerde virgül yoktur.
///
/// `TextInputFormatter`, her tuştan sonra metni alana yazılmadan önce görür:
/// olduğu gibi bırakır, değiştirir veya eskisini geri verir.
final List<TextInputFormatter> decimalInputFormatters = [
  TextInputFormatter.withFunction((oldValue, newValue) {
    final text = newValue.text.replaceAll('.', ',');
    if (!RegExp(r'^\d*,?\d*$').hasMatch(text)) return oldValue;
    // Metnin uzunluğu değişmez, imleç yerinde kalır.
    return newValue.copyWith(text: text);
  }),
];

/// `100000,50` → 100000.5. Okunamazsa null.
double? parseDecimal(String text) =>
    double.tryParse(text.trim().replaceAll(',', '.'));
