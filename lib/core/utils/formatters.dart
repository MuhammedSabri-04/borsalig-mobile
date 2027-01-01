// P05 – Sayı ve zaman biçimleri, P07 – tarih, P13 – piyasa olayının yüzdesi

/// Para, fiyat, oran ve zamanın ekranda yazılışı (02 "Mobilde ortak
/// kurallar"). Sadece gösterim içindir, burada hesap yapılmaz.
abstract final class Formatters {
  /// Uzun eksi işareti: rakamlarla aynı genişlikte ve `+` ile aynı hizada.
  static const _minus = '−';

  /// `1.234,56 ₺`
  static String money(double value) => '${_number(value, 2)} ₺';

  /// `318,40` · `43,1234`. En fazla 4 hane, sondaki sıfırlar en az 2 haneye
  /// kadar atılır.
  static String price(double value) => _number(value, 4, minDecimals: 2);

  /// Kâr/zarar: `+1.234,56 ₺` · `−1.234,56 ₺` · `0,00 ₺`
  static String signedMoney(double value) =>
      '${_plus(value)}${_number(value, 2)} ₺';

  /// Kâr/zarar yüzdesi: `+%2,35` · `−%1,20` · `%0,00`. 2,35 = %2,35.
  static String percent(double value) {
    final number = _number(value, 2);
    return number.startsWith(_minus)
        ? '$_minus%${number.substring(1)}'
        : '${_plus(value)}%$number';
  }

  /// Piyasa olayının yüzdesi, cümle içinde: `%−5` · `%+2,5`.
  static String percentChange(double value) =>
      '%${value < 0 ? _minus : '+'}'
      '${_number(value.abs(), 2, minDecimals: 0)}';

  /// `1.000`
  static String quantity(int value) => _number(value.toDouble(), 0);

  /// Komisyon oranı: 0,002 → `binde 2`, 0,0005 → `binde 0,5`.
  static String commissionRate(double rate) =>
      'binde ${_number(rate * 1000, 2, minDecimals: 0)}';

  /// `21.12.2026 10:00`. Backend'in İstanbul saati dönüştürülmez (M27).
  static String dateTime(DateTime time) => '${date(time)} ${_clock(time)}';

  /// `04.01.2027`
  static String date(DateTime time) =>
      '${_two(time.day)}.${_two(time.month)}.${time.year}';

  /// Grafikte: `24.12 14:12`
  static String shortDateTime(DateTime time) =>
      '${_two(time.day)}.${_two(time.month)} ${_clock(time)}';

  static String _clock(DateTime time) =>
      '${_two(time.hour)}:${_two(time.minute)}';

  static String _two(int value) => value.toString().padLeft(2, '0');

  /// Yuvarlanınca sıfır olan değer işaretsiz yazılır.
  static String _plus(double value) =>
      value > 0 && _number(value, 2) != '0,00' ? '+' : '';

  static String _number(double value, int decimals, {int? minDecimals}) {
    final fixed = value.abs().toStringAsFixed(decimals);
    final [whole, ...rest] = fixed.split('.');
    var fraction = rest.isEmpty ? '' : rest.single;
    while (fraction.length > (minDecimals ?? decimals) &&
        fraction.endsWith('0')) {
      fraction = fraction.substring(0, fraction.length - 1);
    }
    final grouped = whole.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+$)'),
      (_) => '.',
    );
    final isZero = double.parse(fixed) == 0;
    return '${value < 0 && !isZero ? _minus : ''}$grouped'
        '${fraction.isEmpty ? '' : ',$fraction'}';
  }
}
