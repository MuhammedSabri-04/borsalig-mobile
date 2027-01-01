// P04 – Kimlik doğrulama repository arayüzü, P10 – profil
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

  /// Görünen adı değiştirir, kullanıcının son hâlini döner.
  Future<User> updateProfile(String displayName);

  /// Token geçerli kalır, yeniden giriş gerekmez.
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  });
}
