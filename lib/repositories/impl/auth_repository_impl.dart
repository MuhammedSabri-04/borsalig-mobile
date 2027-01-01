// P04 – Kimlik doğrulama repository implementasyonu, P10 – profil
import 'package:borsalig_mobile/models/auth_result.dart';
import 'package:borsalig_mobile/models/login_request.dart';
import 'package:borsalig_mobile/models/register_request.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/repositories/auth_repository.dart';
import 'package:borsalig_mobile/services/api_client.dart';

class AuthRepositoryImpl implements IAuthRepository {
  AuthRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<AuthResult> register(RegisterRequest request) =>
      _authenticate('/auth/register', request.toJson());

  @override
  Future<AuthResult> login(LoginRequest request) =>
      _authenticate('/auth/login', request.toJson());

  /// Token eklenmez, bu yüzden buradaki 401 oturum kapatmaz (M27).
  Future<AuthResult> _authenticate(
    String path,
    Map<String, dynamic> body,
  ) async {
    final data = await _api.post(
      path,
      data: body,
      authenticated: false,
      timeout: ApiClient.wakeUpTimeout,
    );
    return AuthResult.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<void> logout() => _api.post('/auth/logout');

  @override
  Future<User> getMe({bool startup = false}) async {
    final data = await _api.get(
      '/users/me',
      timeout: startup ? ApiClient.wakeUpTimeout : ApiClient.defaultTimeout,
    );
    return User.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<User> updateProfile(String displayName) async {
    final data = await _api.put(
      '/users/me',
      data: {'displayName': displayName},
    );
    return User.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) => _api.put(
    '/users/me/password',
    data: {'oldPassword': oldPassword, 'newPassword': newPassword},
  );
}
