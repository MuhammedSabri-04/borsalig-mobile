// P04 – Testler için sahte kimlik doğrulama repository'si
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
  Completer<void>? gate;

  final logins = <LoginRequest>[];
  final registrations = <RegisterRequest>[];
  int logoutCount = 0;

  /// Her `/users/me` isteği için `startup` değeri.
  final meRequests = <bool>[];

  Future<T> _answer<T>(T Function() value) async {
    // Cevap istek anında belirlenir: test sonradan değiştirirse eski cevap gelir.
    final answer = value();
    final failure = error;
    await gate?.future;
    if (failure != null) throw failure;
    return answer;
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
}
