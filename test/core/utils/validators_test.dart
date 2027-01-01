// P04 – Form kuralı testleri, P07 – lig formu, P08 – liste adı ve hedef fiyat,
// P13 – varlık, piyasa olayı ve duyuru
import 'package:borsalig_mobile/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('FR-AUTH-04 kayıt e-postasının biçimi ve uzunluğu denetlenir', () {
    String email(int length) => '${'a' * (length - 12)}@example.com';
    expect(Validators.newEmail(''), 'E-posta boş olamaz');
    expect(Validators.newEmail('   '), 'E-posta boş olamaz');
    for (final value in ['elif', 'elif@', '@x.com', 'a b@x.com', 'elif@x']) {
      expect(
        Validators.newEmail(value),
        'Geçerli bir e-posta yaz',
        reason: value,
      );
    }
    expect(Validators.newEmail(' elif@example.com '), isNull);
    expect(Validators.newEmail(email(254)), isNull);
    expect(
      Validators.newEmail(email(255)),
      'E-posta en fazla 254 karakter olabilir',
    );
  });

  test('FR-AUTH-04 kayıt şifresi en az 8 karakter, en fazla 72 bayttır', () {
    const short = 'Şifre en az 8 karakter olmalı';
    const long = 'Şifre çok uzun (en fazla 72 bayt)';
    expect(Validators.newPassword(null), short);
    expect(Validators.newPassword('a' * 7), short);
    expect(Validators.newPassword('a' * 8), isNull);
    expect(Validators.newPassword('a' * 72), isNull);
    expect(Validators.newPassword('a' * 73), long);
    // Türkçe harf 2 bayttır.
    expect(Validators.newPassword('ş' * 36), isNull);
    expect(Validators.newPassword('ş' * 37), long);
  });

  test('FR-AUTH-04 görünen ad boşluklar atılınca 1–50 karakterdir', () {
    expect(Validators.displayName('  '), 'Görünen ad boş olamaz');
    expect(Validators.displayName(' E '), isNull);
    expect(Validators.displayName(' ${'a' * 50} '), isNull);
    expect(
      Validators.displayName('a' * 51),
      'Görünen ad en fazla 50 karakter olabilir',
    );
  });

  test('FR-AUTH-06 girişte sadece boş alan engellenir', () {
    expect(Validators.loginEmail(' '), 'E-posta boş olamaz');
    expect(Validators.loginEmail('elif'), isNull);
    expect(Validators.loginPassword(''), 'Şifre boş olamaz');
    expect(Validators.loginPassword(' '), isNull);
    expect(Validators.loginPassword('kısa'), isNull);
  });

  test('FR-LGE-02 lig adı boşluklar atılınca 3–50 karakterdir', () {
    const message = 'Lig adı 3-50 karakter olmalı';
    for (final name in ['', '  ab  ', 'a' * 51]) {
      expect(Validators.leagueName(name), message, reason: name);
    }
    for (final name in ['abc', ' ${'a' * 50} ']) {
      expect(Validators.leagueName(name), isNull, reason: name);
    }
  });

  test('FR-LGE-02 başlangıç bakiyesi 1.000–10.000.000 ve iki hanedir', () {
    const range = 'Başlangıç bakiyesi 1.000 ile 10.000.000 arasında olmalı';
    const decimals = 'Başlangıç bakiyesi en fazla 2 ondalık haneli olabilir';
    for (final text in ['', ',', '999,99', '10000000,01', '0']) {
      expect(Validators.startingBalance(text), range, reason: text);
    }
    expect(Validators.startingBalance('1000,505'), decimals);
    for (final text in [
      '1000',
      '1000,5',
      '1000,50',
      '10000000',
      '10000000,0',
    ]) {
      expect(Validators.startingBalance(text), isNull, reason: text);
    }
  });

  test('FR-LGE-03 davet kodunun sadece boş olup olmadığına bakılır', () {
    expect(Validators.inviteCode(' '), 'Davet kodu boş olamaz');
    expect(Validators.inviteCode(' kmp7x4qa '), isNull);
    expect(Validators.inviteCode('KMP'), isNull);
  });

  test('FR-WCH-01 liste adı boşluklar atılınca 1–50 karakterdir', () {
    for (final name in ['', '   ']) {
      expect(Validators.watchlistName(name), 'Liste adı boş olamaz');
    }
    expect(
      Validators.watchlistName('a' * 51),
      'Liste adı en fazla 50 karakter olabilir',
    );
    for (final name in ['a', ' ${'a' * 50} ']) {
      expect(Validators.watchlistName(name), isNull, reason: name);
    }
  });

  test('FR-ALR-01 hedef fiyat en az 0,0001, en fazla 10 tam ve 4 ondalık '
      'hanedir', () {
    for (final text in ['', ' ', ',']) {
      expect(Validators.targetPrice(text), 'Hedef fiyat yaz', reason: text);
    }
    for (final text in ['0', '0,0', '0,00009']) {
      expect(
        Validators.targetPrice(text),
        'Hedef fiyat en az 0,0001 olabilir',
        reason: text,
      );
    }
    for (final text in ['10000000000', '1,00005', '12345678901,5']) {
      expect(
        Validators.targetPrice(text),
        'Hedef fiyat en fazla 10 tam ve 4 ondalık haneli olabilir',
        reason: text,
      );
    }
    for (final text in ['0,0001', '318,40', '318.40', '9999999999,9999']) {
      expect(Validators.targetPrice(text), isNull, reason: text);
    }
  });

  test('FR-MKT-10 sembol 1–20 büyük harf ve rakamdır', () {
    for (final symbol in ['', ' ', 'A-1', 'İŞ', 'thyao', 'A' * 21]) {
      expect(
        Validators.instrumentSymbol(symbol),
        'Sembol 1-20 karakter olmalı, sadece harf (A-Z) ve rakam içerebilir',
        reason: symbol,
      );
    }
    for (final symbol in ['A', 'DENEME1', ' THYAO ', 'A' * 20]) {
      expect(Validators.instrumentSymbol(symbol), isNull, reason: symbol);
    }
  });

  test('FR-MKT-10 varlık adı boşluklar atılınca 1–100 karakterdir', () {
    for (final name in ['', '   ']) {
      expect(Validators.instrumentName(name), 'Varlık adı boş olamaz');
    }
    expect(
      Validators.instrumentName('a' * 101),
      'Varlık adı en fazla 100 karakter olabilir',
    );
    for (final name in ['a', ' ${'a' * 100} ']) {
      expect(Validators.instrumentName(name), isNull, reason: name);
    }
  });

  test('FR-MKT-10 başlangıç fiyatı en az 0,0001, en fazla 10 tam ve 4 ondalık '
      'hanedir', () {
    for (final text in ['', ',']) {
      expect(
        Validators.initialPrice(text),
        'Başlangıç fiyatı yaz',
        reason: text,
      );
    }
    for (final text in ['0', '0,00001']) {
      expect(
        Validators.initialPrice(text),
        'Başlangıç fiyatı en az 0,0001 olabilir',
        reason: text,
      );
    }
    for (final text in ['12345678901', '10000000000', '1,00005']) {
      expect(
        Validators.initialPrice(text),
        'Başlangıç fiyatı en fazla 10 tam ve 4 ondalık haneli olabilir',
        reason: text,
      );
    }
    for (final text in ['0,0001', '12,5', '9999999999,9999']) {
      expect(Validators.initialPrice(text), isNull, reason: text);
    }
  });

  test('FR-SIM-08 yüzde 0’dan büyük, en fazla 50 ve 2 ondalıktır', () {
    const messages = {
      '': 'Yüzde yaz',
      ',': 'Yüzde yaz',
      '0': 'Yüzde 0 olamaz',
      '0,00': 'Yüzde 0 olamaz',
      '50,01': 'Yüzde en fazla 50 olabilir',
      '51': 'Yüzde en fazla 50 olabilir',
      '2,345': 'Yüzde en fazla 2 ondalık haneli olabilir',
      '0,001': 'Yüzde en fazla 2 ondalık haneli olabilir',
    };
    for (final MapEntry(key: text, value: message) in messages.entries) {
      expect(Validators.eventPercent(text), message, reason: text);
    }
    for (final text in ['50', '50,00', '0,01', '2,5', '5']) {
      expect(Validators.eventPercent(text), isNull, reason: text);
    }
  });

  test('FR-ANN-02 duyuru başlığı boşluklar atılınca 3–100 karakterdir', () {
    for (final title in ['', '     ', 'ab', ' ab ', 'a' * 101]) {
      expect(
        Validators.announcementTitle(title),
        'Başlık 3-100 karakter olmalı',
        reason: title,
      );
    }
    for (final title in ['abc', 'a' * 100, ' ${'a' * 100} ']) {
      expect(Validators.announcementTitle(title), isNull, reason: title);
    }
  });

  test('FR-ANN-02 duyuru metni 1–2000 karakterdir, emoji iki sayılır', () {
    for (final body in ['', ' \n ']) {
      expect(Validators.announcementBody(body), 'Metin boş olamaz');
    }
    for (final body in ['a' * 2001, '🚀' * 1000 + 'a']) {
      expect(
        Validators.announcementBody(body),
        'Metin en fazla 2000 karakter olabilir',
      );
    }
    for (final body in ['a', 'Bir\nİki', ' ${'a' * 2000}\n', '🚀' * 1000]) {
      expect(Validators.announcementBody(body), isNull);
    }
  });
}
