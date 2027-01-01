// P04 – Kimlik doğrulama repository testleri, P10 – profil
import 'package:borsalig_mobile/models/login_request.dart';
import 'package:borsalig_mobile/models/register_request.dart';
import 'package:borsalig_mobile/repositories/impl/auth_repository_impl.dart';
import 'package:borsalig_mobile/services/api_client.dart';
import 'package:borsalig_mobile/services/token_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_http_adapter.dart';
import '../support/test_users.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const wakeUp = Duration(seconds: 150);
  const normal = Duration(seconds: 30);
  late FakeHttpAdapter http;
  late AuthRepositoryImpl repository;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({'auth_token': 'token-1'});
    final tokens = TokenStorage();
    await tokens.read();
    http = FakeHttpAdapter(
      (request) => switch (request.path) {
        '/users/me' => okAnswer(userJson(investor)),
        '/auth/logout' || '/users/me/password' => okAnswer(null),
        _ => okAnswer({'token': 'token-2', 'user': userJson(investor)}),
      },
    );
    repository = AuthRepositoryImpl(
      ApiClient(
        baseUrl: 'https://example.com/api/v1',
        tokenStorage: tokens,
        httpAdapter: http,
      ),
    );
  });

  test('FR-AUTH-02 kayıt gövdesinde rol yoktur, token gönderilmez', () async {
    final result = await repository.register(
      const RegisterRequest(
        email: 'elif@example.com',
        password: 'ornek-sifre',
        displayName: 'Elif Demir',
      ),
    );
    final request = http.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/auth/register');
    expect(request.data, {
      'email': 'elif@example.com',
      'password': 'ornek-sifre',
      'displayName': 'Elif Demir',
    });
    expect(request.headers, isNot(contains('Authorization')));
    expect(result.token, 'token-2');
  });

  test('FR-AUTH-05 giriş isteği token olmadan gider', () async {
    await repository.login(
      const LoginRequest(email: 'elif@example.com', password: 'ornek-sifre'),
    );
    final request = http.requests.single;
    expect(request.path, '/auth/login');
    expect(request.data, {
      'email': 'elif@example.com',
      'password': 'ornek-sifre',
    });
    expect(request.headers, isNot(contains('Authorization')));
  });

  test('FR-AUTH-15 çıkış isteği token ile gider', () async {
    await repository.logout();
    final request = http.requests.single;
    expect(request.path, '/auth/logout');
    expect(request.headers['Authorization'], 'Bearer token-1');
  });

  test('FR-AUTH-13 ad değiştirme sadece görünen adı gönderir', () async {
    final user = await repository.updateProfile('Elif D.');
    final request = http.requests.single;
    expect((request.method, request.path), ('PUT', '/users/me'));
    expect(request.data, {'displayName': 'Elif D.'});
    expect(request.headers['Authorization'], 'Bearer token-1');
    expect(user.id, investor.id);
  });

  test('FR-AUTH-14 şifre değiştirme eski ve yeni şifreyi gönderir', () async {
    await repository.changePassword(
      oldPassword: ' eski ',
      newPassword: 'yeni-ornek',
    );
    final request = http.requests.single;
    expect((request.method, request.path), ('PUT', '/users/me/password'));
    expect(request.data, {
      'oldPassword': ' eski ',
      'newPassword': 'yeni-ornek',
    });
    expect(request.headers['Authorization'], 'Bearer token-1');
  });

  test(
    'NFR-MOB-03 açılış, giriş ve kayıt 150, diğerleri 30 sn bekler',
    () async {
      await repository.login(const LoginRequest(email: 'a', password: 'b'));
      await repository.register(
        const RegisterRequest(email: 'a', password: 'b', displayName: 'c'),
      );
      await repository.getMe(startup: true);
      await repository.getMe();
      await repository.logout();
      expect(
        [for (final request in http.requests) request.receiveTimeout],
        [wakeUp, wakeUp, wakeUp, normal, normal],
      );
      expect(
        [for (final request in http.requests) request.connectTimeout],
        [wakeUp, wakeUp, wakeUp, normal, normal],
      );
    },
  );
}
