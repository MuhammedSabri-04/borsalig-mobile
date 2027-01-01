// P04 – Form kuralları, P07 – lig formu, P08 – liste adı ve hedef fiyat,
// P10 – şifre değiştirme
import 'dart:convert';

import 'package:borsalig_mobile/core/utils/decimal_input.dart';

/// Alan geçerliyse null, değilse alanın altında görünecek mesaj.
///
/// Sadece kolaylık içindir, kuralın sahibi backend'dir (FR-AUTH-04).
abstract final class Validators {
  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  /// Giriş formunda biçime bakılmaz: yanlış e-postayı backend 401 ile söyler.
  static String? loginEmail(String? value) =>
      _trimmed(value).isEmpty ? 'E-posta boş olamaz' : null;

  static String? loginPassword(String? value) =>
      (value ?? '').isEmpty ? 'Şifre boş olamaz' : null;

  static String? newEmail(String? value) {
    final email = _trimmed(value);
    if (email.isEmpty) return 'E-posta boş olamaz';
    if (email.length > 254) return 'E-posta en fazla 254 karakter olabilir';
    if (!_emailPattern.hasMatch(email)) return 'Geçerli bir e-posta yaz';
    return null;
  }

  /// Üst sınır karakter değil bayttır, çünkü BCrypt 72 bayttan uzununu
  /// işleyemez. Türkçe harfler 2 bayttır.
  static String? newPassword(String? value) {
    final password = value ?? '';
    if (password.length < 8) return 'Şifre en az 8 karakter olmalı';
    if (utf8.encode(password).length > 72) {
      return 'Şifre çok uzun (en fazla 72 bayt)';
    }
    return null;
  }

  /// Uzunluğa bakılmaz: şifrenin doğru olup olmadığını backend söyler.
  static String? oldPassword(String? value) =>
      (value ?? '').isEmpty ? 'Eski şifre boş olamaz' : null;

  static String? passwordRepeat(String? value, String password) =>
      value == password ? null : 'Şifreler aynı değil';

  static String? displayName(String? value) {
    final name = _trimmed(value);
    if (name.isEmpty) return 'Görünen ad boş olamaz';
    if (name.length > 50) return 'Görünen ad en fazla 50 karakter olabilir';
    return null;
  }

  static String? leagueName(String? value) {
    final length = _trimmed(value).length;
    return length < 3 || length > 50 ? 'Lig adı 3-50 karakter olmalı' : null;
  }

  static String? startingBalance(String? value) {
    final text = _trimmed(value);
    final balance = parseDecimal(text);
    if (balance == null || balance < 1000 || balance > 10000000) {
      return 'Başlangıç bakiyesi 1.000 ile 10.000.000 arasında olmalı';
    }
    if (RegExp(r',\d{3,}$').hasMatch(text)) {
      return 'Başlangıç bakiyesi en fazla 2 ondalık haneli olabilir';
    }
    return null;
  }

  /// Uzunluğa bakılmaz: boşlukla yapıştırılan kodu da backend kabul eder.
  static String? inviteCode(String? value) =>
      _trimmed(value).isEmpty ? 'Davet kodu boş olamaz' : null;

  static String? watchlistName(String? value) {
    final name = _trimmed(value);
    if (name.isEmpty) return 'Liste adı boş olamaz';
    if (name.length > 50) return 'Liste adı en fazla 50 karakter olabilir';
    return null;
  }

  static String? targetPrice(String? value) {
    final text = _trimmed(value);
    final price = parseDecimal(text);
    if (price == null) return 'Hedef fiyat yaz';
    if (price < 0.0001) return 'Hedef fiyat en az 0,0001 olabilir';
    if (price >= 10000000000 || RegExp(r',\d{5,}$').hasMatch(text)) {
      return 'Hedef fiyat en fazla 10 tam ve 4 ondalık haneli olabilir';
    }
    return null;
  }

  static String _trimmed(String? value) => (value ?? '').trim();
}
