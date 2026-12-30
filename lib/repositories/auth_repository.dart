// P04 – Kimlik doğrulama repository arayüzü
import 'package:borsalig_mobile/models/auth_result.dart';
import 'package:borsalig_mobile/models/login_request.dart';
import 'package:borsalig_mobile/models/register_request.dart';
import 'package:borsalig_mobile/models/user.dart';

abstract interface class IAuthRepository {
  Future<AuthResult> register(RegisterRequest request);

  Future<AuthResult> login(LoginRequest request);

  Future<void> logout();

  /// [startup]: uygulama açılırken sunucu uyuyor olabilir, daha uzun beklenir.
  Future<User> getMe({bool startup = false});
}
