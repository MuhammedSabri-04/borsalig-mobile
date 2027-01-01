// P13 – Sembol alanı testleri
import 'package:borsalig_mobile/core/utils/symbol_input.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TextEditingValue edit(
    TextEditingValue old,
    String text, {
    required int cursor,
  }) {
    final typed = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: cursor),
    );
    return symbolInputFormatters.fold(
      typed,
      (value, formatter) => formatter.formatEditUpdate(old, value),
    );
  }

  /// [keys]'i alanın sonuna tek tek yazar.
  TextEditingValue type(String keys) {
    var value = TextEditingValue.empty;
    for (final key in keys.split('')) {
      final text = value.text + key;
      value = edit(value, text, cursor: text.length);
      expect(value.selection.end, value.text.length);
    }
    return value;
  }

  test('FR-MKT-10 sembol büyük harfe döner, harf ve rakam dışı yazılmaz', () {
    expect(type('thyao').text, 'THYAO');
    expect(type('A-1').text, 'A1');
    expect(type('deneme 1.').text, 'DENEME1');
    // Türkçe "İ" ve "Ş" backend'de geçersizdir, hiç yazılmaz.
    expect(type('İŞ').text, '');
    expect(type('işık').text, 'IIK');
  });

  test('FR-MKT-10 yapıştırılan metin temizlenir', () {
    final value = edit(TextEditingValue.empty, 'ak bnk!', cursor: 7);
    expect(value.text, 'AKBNK');
    expect(value.selection.end, 5);
  });

  test('FR-MKT-10 ortaya yazınca imleç yerinde kalır', () {
    final old = type('AKBNK');
    final letter = edit(old, 'AKxBNK', cursor: 3);
    expect((letter.text, letter.selection.end), ('AKXBNK', 3));
    final ignored = edit(old, 'AK-BNK', cursor: 3);
    expect((ignored.text, ignored.selection.end), ('AKBNK', 2));
  });

  test('FR-MKT-10 sembol 20 karakterde durur', () {
    final full = type('a' * 25);
    expect(full.text, 'A' * 20);
    // Doluyken ortaya yazılan harf alınmaz, son harf de kaybolmaz.
    final more = edit(full, 'Ab${'A' * 19}', cursor: 2);
    expect(more.text, 'A' * 20);
  });
}
