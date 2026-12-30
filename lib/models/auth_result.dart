// P04 – Giriş ve kayıt cevabı
import 'package:borsalig_mobile/models/user.dart';

/// API'de `DtoAuth`. Token'ın süresi bilerek okunmaz: dolduğunu backend 401
/// ile söyler (M27).
class AuthResult {
  const AuthResult({required this.token, required this.user});

  factory AuthResult.fromJson(Map<String, dynamic> json) => AuthResult(
    token: json['token'] as String,
    user: User.fromJson(json['user'] as Map<String, dynamic>),
  );

  final String token;
  final User user;
}
