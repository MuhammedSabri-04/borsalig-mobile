// P04 – Form kuralları
import 'dart:convert';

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

  static String? displayName(String? value) {
    final name = _trimmed(value);
    if (name.isEmpty) return 'Görünen ad boş olamaz';
    if (name.length > 50) return 'Görünen ad en fazla 50 karakter olabilir';
    return null;
  }

  static String _trimmed(String? value) => (value ?? '').trim();
}
