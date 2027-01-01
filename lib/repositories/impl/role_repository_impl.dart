// P12 – Rol yönetimi repository implementasyonu
import 'package:borsalig_mobile/models/permission_info.dart';
import 'package:borsalig_mobile/models/role.dart';
import 'package:borsalig_mobile/repositories/role_repository.dart';
import 'package:borsalig_mobile/services/api_client.dart';

class RoleRepositoryImpl implements IRoleRepository {
  RoleRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<Role>> getRoles() async =>
      _list(await _api.get('/admin/roles'), Role.fromJson);

  @override
  Future<List<PermissionInfo>> getPermissions() async =>
      _list(await _api.get('/admin/permissions'), PermissionInfo.fromJson);

  @override
  Future<Role> updatePermissions(int roleId, List<String> codes) async {
    final data = await _api.put(
      '/admin/roles/$roleId/permissions',
      data: {'permissions': codes},
    );
    return Role.fromJson(data as Map<String, dynamic>);
  }

  List<T> _list<T>(dynamic data, T Function(Map<String, dynamic>) fromJson) => [
    for (final item in data as List) fromJson(item as Map<String, dynamic>),
  ];
}
