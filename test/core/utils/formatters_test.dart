// P05 – Sayı ve zaman biçimi testleri, P07 – tarih, P13 – olay yüzdesi
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('NFR-API-07 para iki hane, binlik noktalı yazılır', () {
    expect(Formatters.money(1234.56), '1.234,56 ₺');
    expect(Formatters.money(100000), '100.000,00 ₺');
    expect(Formatters.money(12345678.9), '12.345.678,90 ₺');
    expect(Formatters.money(0), '0,00 ₺');
    expect(Formatters.money(-1847.85), '−1.847,85 ₺');
  });

  test('NFR-API-07 fiyat 2–4 hanedir', () {
    expect(Formatters.price(310), '310,00');
    expect(Formatters.price(43.1234), '43,1234');
    expect(Formatters.price(43.12), '43,12');
    expect(Formatters.price(43.125), '43,125');
    expect(Formatters.price(95000), '95.000,00');
    expect(Formatters.price(0.0001), '0,0001');
  });

  test('NFR-API-07 kâr/zarar işaretlidir, sıfır işaretsizdir', () {
    expect(Formatters.signedMoney(1234.56), '+1.234,56 ₺');
    expect(Formatters.signedMoney(-207.5), '−207,50 ₺');
    expect(Formatters.signedMoney(0), '0,00 ₺');
    expect(Formatters.signedMoney(-0.001), '0,00 ₺');
    expect(Formatters.signedMoney(0.001), '0,00 ₺');
    expect(Formatters.percent(2.35), '+%2,35');
    expect(Formatters.percent(-1.2), '−%1,20');
    expect(Formatters.percent(0), '%0,00');
  });

  test('FR-SIM-08 piyasa olayının yüzdesi', () {
    expect(Formatters.percentChange(-5), '%−5');
    expect(Formatters.percentChange(2.5), '%+2,5');
    expect(Formatters.percentChange(-0.01), '%−0,01');
    expect(Formatters.percentChange(50), '%+50');
  });

  test('NFR-API-07 adet ve komisyon oranı', () {
    expect(Formatters.quantity(80), '80');
    expect(Formatters.quantity(1000), '1.000');
    expect(Formatters.quantity(2147483647), '2.147.483.647');
    expect(Formatters.commissionRate(0.002), 'binde 2');
    expect(Formatters.commissionRate(0.001), 'binde 1');
    expect(Formatters.commissionRate(0.0005), 'binde 0,5');
    expect(Formatters.commissionRate(0.0125), 'binde 12,5');
  });

  test('NFR-API-08 zaman olduğu gibi yazılır', () {
    final time = DateTime.parse('2026-12-04T09:05:00');
    expect(Formatters.dateTime(time), '04.12.2026 09:05');
    expect(Formatters.shortDateTime(time), '04.12 09:05');
    expect(Formatters.date(time), '04.12.2026');
  });
}
