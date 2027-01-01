// P11 – Kullanıcı yönetimi repository testleri
import 'package:borsalig_mobile/models/role_name.dart';
import 'package:borsalig_mobile/models/user_create_request.dart';
import 'package:borsalig_mobile/models/user_filter.dart';
import 'package:borsalig_mobile/repositories/impl/user_repository_impl.dart';
import 'package:borsalig_mobile/services/api_client.dart';
import 'package:borsalig_mobile/services/token_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_http_adapter.dart';

const _user = {
  'id': 31,
  'email': 'onur@example.com',
  'displayName': 'Onur Çelik',
  'role': 'VIEWER',
  'active': false,
  'createdAt': '2026-12-15T13:22:00',
};

void main() {
  late FakeHttpAdapter http;
  late UserRepositoryImpl repository;

  void answerWith(Object? data) {
    http = FakeHttpAdapter((_) => okAnswer(data));
    repository = UserRepositoryImpl(
      ApiClient(
        baseUrl: 'https://example.com/api/v1',
        tokenStorage: TokenStorage(),
        httpAdapter: http,
      ),
    );
  }

  /// Tek isteğin metodu, yolu ve gövdesi.
  void expectSent(String method, String path, [Object? body]) {
    final request = http.requests.single;
    expect((request.method, request.path), (method, path));
    expect(request.data, body);
  }

  test('FR-USR-01 arama ve rol parametre olarak gider, seçilmeyen '
      'gönderilmez', () async {
    for (final (filter, parameters) in [
      (const UserFilter(), <String, Object>{}),
      (const UserFilter(query: 'onur'), {'q': 'onur'}),
      (const UserFilter(roleCode: 'VIEWER'), {'role': 'VIEWER'}),
      (
        const UserFilter(query: 'onur', roleCode: 'ADMIN'),
        {'q': 'onur', 'role': 'ADMIN'},
      ),
    ]) {
      answerWith({
        'content': [_user],
        'page': 1,
        'size': 20,
        'totalElements': 21,
        'totalPages': 2,
      });
      final result = await repository.getUsers(filter, page: 1, size: 20);
      expect(result.content.single.displayName, 'Onur Çelik');
      expect(result.hasMore, isFalse);
      expectSent('GET', '/admin/users');
      expect(http.requests.single.queryParameters, {
        ...parameters,
        'page': 1,
        'size': 20,
      });
    }
  });

  test('FR-USR-02 tek kullanıcı id ile okunur', () async {
    answerWith(_user);
    expect((await repository.getUser(31)).email, 'onur@example.com');
    expectSent('GET', '/admin/users/31');
  });

  test('FR-USR-03 eklenen kullanıcının dört alanı gövdededir', () async {
    answerWith(_user);
    final user = await repository.createUser(
      const UserCreateRequest(
        email: 'onur@example.com',
        password: 'ornek-sifre',
        displayName: 'Onur Çelik',
        roleCode: 'VIEWER',
      ),
    );
    expect(user.id, 31);
    expectSent('POST', '/admin/users', {
      'email': 'onur@example.com',
      'password': 'ornek-sifre',
      'displayName': 'Onur Çelik',
      'role': 'VIEWER',
    });
  });

  test('FR-USR-04 rol koduyla gider, kullanıcının son hâli döner', () async {
    answerWith(_user);
    final user = await repository.changeRole(31, RoleName.viewer);
    expect(user.roleLabel, 'İzleyici');
    expectSent('PUT', '/admin/users/31/role', {'role': 'VIEWER'});
  });

  test('FR-USR-05 aktiflik doğru veya yanlış olarak gider', () async {
    for (final active in [true, false]) {
      answerWith({..._user, 'active': active});
      final user = await repository.setActive(31, active: active);
      expect(user.isActive, active);
      expectSent('PUT', '/admin/users/31/active', {'active': active});
    }
  });

  test('FR-USR-07 silme gövdesizdir, cevabı boştur', () async {
    answerWith(null);
    await repository.deleteUser(31);
    expectSent('DELETE', '/admin/users/31');
  });
}
