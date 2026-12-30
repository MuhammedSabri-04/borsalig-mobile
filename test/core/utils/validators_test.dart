// P04 – Form kuralı testleri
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
}
