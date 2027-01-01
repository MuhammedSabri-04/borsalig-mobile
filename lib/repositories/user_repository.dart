// P11 – Kullanıcı yönetimi repository arayüzü
import 'package:borsalig_mobile/models/admin_user.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/models/role_name.dart';
import 'package:borsalig_mobile/models/user_create_request.dart';
import 'package:borsalig_mobile/models/user_filter.dart';

abstract interface class IUserRepository {
  /// Yeniden eskiye.
  Future<PageResult<AdminUser>> getUsers(
    UserFilter filter, {
    required int page,
    required int size,
  });

  Future<AdminUser> getUser(int id);

  Future<AdminUser> createUser(UserCreateRequest request);

  /// Kullanıcının son hâlini döner.
  Future<AdminUser> changeRole(int id, RoleName role);

  /// Kullanıcının son hâlini döner.
  Future<AdminUser> setActive(int id, {required bool active});

  /// Geçmişi olan kullanıcıyı backend silmez (422). Geri alınamaz.
  Future<void> deleteUser(int id);
}
