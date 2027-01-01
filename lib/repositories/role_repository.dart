// P12 – Rol yönetimi repository arayüzü
import 'package:borsalig_mobile/models/permission_info.dart';
import 'package:borsalig_mobile/models/role.dart';

abstract interface class IRoleRepository {
  /// Dört rol, sırası sabit.
  Future<List<Role>> getRoles();

  Future<List<PermissionInfo>> getPermissions();

  /// [codes] eski listenin yerine geçer: gönderilmeyen kod rolden çıkar. Rolün
  /// son hâlini döner.
  Future<Role> updatePermissions(int roleId, List<String> codes);
}
