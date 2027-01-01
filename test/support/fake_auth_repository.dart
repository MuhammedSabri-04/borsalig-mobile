// P04 – Testler için sahte kimlik doğrulama repository'si, P10 – profil
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/auth_result.dart';
import 'package:borsalig_mobile/models/login_request.dart';
import 'package:borsalig_mobile/models/register_request.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/repositories/auth_repository.dart';

import 'test_users.dart';

/// Gelen istekleri sayar. [error] doluysa hata verir, [gate] doluysa test onu
/// tamamlayana kadar cevap vermez.
class FakeAuthRepository implements IAuthRepository {
  FakeAuthRepository({this.user = investor, this.token = 'token-1'});

  User user;
  String token;
  ApiException? error;

  /// Sadece ad ve şifre değiştirmenin hatası.
  ApiException? profileError;
  Completer<void>? gate;

  final logins = <LoginRequest>[];
  final registrations = <RegisterRequest>[];
  int logoutCount = 0;

  /// Her `/users/me` isteği için `startup` değeri.
  final meRequests = <bool>[];
  final names = <String>[];
  final passwords = <({String oldPassword, String newPassword})>[];

  Future<T> _answer<T>(T Function() value, [ApiException? ownError]) async {
    // Cevap istek anında belirlenir: test sonradan değiştirirse eski cevap gelir.
    final failure = ownError ?? error;
    final answer = failure == null ? value() : null;
    await gate?.future;
    if (failure != null) throw failure;
    return answer as T;
  }

  @override
  Future<AuthResult> login(LoginRequest request) {
    logins.add(request);
    return _answer(() => AuthResult(token: token, user: user));
  }

  @override
  Future<AuthResult> register(RegisterRequest request) {
    registrations.add(request);
    return _answer(() => AuthResult(token: token, user: user));
  }

  @override
  Future<void> logout() {
    logoutCount++;
    return _answer(() {});
  }

  @override
  Future<User> getMe({bool startup = false}) {
    meRequests.add(startup);
    return _answer(() => user);
  }

  @override
  Future<User> updateProfile(String displayName) {
    names.add(displayName);
    return _answer(() => user = renamed(user, displayName), profileError);
  }

  @override
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) {
    passwords.add((oldPassword: oldPassword, newPassword: newPassword));
    return _answer(() {}, profileError);
  }
}
