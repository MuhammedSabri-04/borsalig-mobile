// P03 – Token saklama
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Token'ı Android'in şifreli deposunda tutar. Tek yeri burasıdır.
class TokenStorage {
  TokenStorage([this._storage = const FlutterSecureStorage()]);

  static const _key = 'auth_token';

  final FlutterSecureStorage _storage;
  String? _current;

  /// Bellekteki kopya. Interceptor her istekte depoyu beklemesin diye var.
  String? get current => _current;

  Future<String?> read() async {
    try {
      _current = await _storage.read(key: _key);
    } on PlatformException {
      // Şifresi çözülemeyen token işe yaramaz: silinir, yeniden giriş istenir.
      await delete();
    }
    return _current;
  }

  Future<void> write(String token) async {
    _current = token;
    await _storage.write(key: _key, value: token);
  }

  Future<void> delete() async {
    _current = null;
    await _storage.delete(key: _key);
  }
}
