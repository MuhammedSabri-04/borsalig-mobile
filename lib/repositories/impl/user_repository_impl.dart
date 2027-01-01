// P11 – Kullanıcı yönetimi repository implementasyonu
import 'package:borsalig_mobile/models/admin_user.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/models/role_name.dart';
import 'package:borsalig_mobile/models/user_create_request.dart';
import 'package:borsalig_mobile/models/user_filter.dart';
import 'package:borsalig_mobile/repositories/user_repository.dart';
import 'package:borsalig_mobile/services/api_client.dart';

class UserRepositoryImpl implements IUserRepository {
  UserRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<PageResult<AdminUser>> getUsers(
    UserFilter filter, {
    required int page,
    required int size,
  }) async {
    final data = await _api.get(
      '/admin/users',
      query: {
        if (filter.query.isNotEmpty) 'q': filter.query,
        'role': ?filter.roleCode,
        'page': page,
        'size': size,
      },
    );
    return PageResult.fromJson(
      data as Map<String, dynamic>,
      AdminUser.fromJson,
    );
  }

  @override
  Future<AdminUser> getUser(int id) async =>
      _user(await _api.get('/admin/users/$id'));

  @override
  Future<AdminUser> createUser(UserCreateRequest request) async =>
      _user(await _api.post('/admin/users', data: request.toJson()));

  @override
  Future<AdminUser> changeRole(int id, RoleName role) async =>
      _user(await _api.put('/admin/users/$id/role', data: {'role': role.code}));

  @override
  Future<AdminUser> setActive(int id, {required bool active}) async => _user(
    await _api.put('/admin/users/$id/active', data: {'active': active}),
  );

  @override
  Future<void> deleteUser(int id) => _api.delete('/admin/users/$id');

  static AdminUser _user(Object? data) =>
      AdminUser.fromJson(data as Map<String, dynamic>);
}
