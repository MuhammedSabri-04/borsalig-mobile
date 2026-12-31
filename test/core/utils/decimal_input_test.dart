// P07 – Ondalık sayı alanı testleri
import 'package:borsalig_mobile/core/utils/decimal_input.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// [keys]'i alana tek tek yazar.
  String type(String keys) {
    var value = TextEditingValue.empty;
    for (final key in keys.split('')) {
      final text = value.text + key;
      final typed = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
      for (final formatter in decimalInputFormatters) {
        value = formatter.formatEditUpdate(value, typed);
      }
    }
    expect(value.selection.end, lessThanOrEqualTo(value.text.length));
    return value.text;
  }

  test('NFR-API-07 nokta virgüle döner, ikinci ayırıcı yazılmaz', () {
    expect(type('100000,50'), '100000,50');
    expect(type('100000.50'), '100000,50');
    expect(type('1.000.000'), '1,000000');
    expect(type('12a-3 4'), '1234');
  });

  test('NFR-API-07 virgüllü metin sayıya çevrilir', () {
    expect(parseDecimal('100000,50'), 100000.5);
    expect(parseDecimal(' 1000 '), 1000);
    expect(parseDecimal('0,0001'), 0.0001);
    expect(parseDecimal(''), isNull);
    expect(parseDecimal(','), isNull);
    expect(parseDecimal('1,2,3'), isNull);
  });
}
