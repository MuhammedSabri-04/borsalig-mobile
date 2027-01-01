// P12 – Rol yönetimi repository testleri
import 'package:borsalig_mobile/repositories/impl/role_repository_impl.dart';
import 'package:borsalig_mobile/services/api_client.dart';
import 'package:borsalig_mobile/services/token_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_http_adapter.dart';

const _viewer = {
  'id': 4,
  'name': 'VIEWER',
  'permissions': ['LEAGUE_READ'],
};

void main() {
  late FakeHttpAdapter http;
  late RoleRepositoryImpl repository;

  void answerWith(Object? data) {
    http = FakeHttpAdapter((_) => okAnswer(data));
    repository = RoleRepositoryImpl(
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

  test('FR-ROLE-01 roller sayfasız liste olarak, geldiği sırayla '
      'okunur', () async {
    answerWith([
      {
        'id': 1,
        'name': 'ADMIN',
        'permissions': ['LEAGUE_READ', 'ROLE_MANAGE'],
      },
      _viewer,
    ]);
    final roles = await repository.getRoles();
    expect([for (final role in roles) role.code], ['ADMIN', 'VIEWER']);
    expect(roles.last.permissions, {'LEAGUE_READ'});
    expectSent('GET', '/admin/roles');
  });

  test('FR-ROLE-02 yetki kodları açıklamalarıyla okunur', () async {
    answerWith([
      {'code': 'ORDER_CREATE', 'description': 'Emir verme'},
    ]);
    final info = (await repository.getPermissions()).single;
    expect((info.code, info.description), ('ORDER_CREATE', 'Emir verme'));
    expectSent('GET', '/admin/permissions');
  });

  test(
    'FR-ROLE-03 gövdede listenin tamamı gider, boş liste de gider',
    () async {
      for (final codes in [
        ['ORDER_CREATE', 'LEAGUE_READ'],
        <String>[],
      ]) {
        answerWith({..._viewer, 'permissions': codes});
        final role = await repository.updatePermissions(4, codes);
        expect(role.id, 4);
        expect(role.permissions, codes.toSet());
        expectSent('PUT', '/admin/roles/4/permissions', {'permissions': codes});
      }
    },
  );
}
