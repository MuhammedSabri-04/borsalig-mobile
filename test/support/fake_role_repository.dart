// P12 – Testler için sahte rol yönetimi repository'si
import 'dart:async';

import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/permission_info.dart';
import 'package:borsalig_mobile/models/role.dart';
import 'package:borsalig_mobile/repositories/role_repository.dart';

import 'test_users.dart';

/// Backend'in 22 kodu ve açıklaması, onun sırasıyla.
const permissionInfos = [
  PermissionInfo(
    code: Permissions.userRead,
    description: 'Kullanıcıları listeleme ve görüntüleme',
  ),
  PermissionInfo(
    code: Permissions.userCreate,
    description: 'Kullanıcı oluşturma',
  ),
  PermissionInfo(
    code: Permissions.userUpdate,
    description: 'Kullanıcının rolünü ve aktifliğini değiştirme',
  ),
  PermissionInfo(code: Permissions.userDelete, description: 'Kullanıcı silme'),
  PermissionInfo(
    code: Permissions.roleManage,
    description: 'Rollerin yetki listesini yönetme',
  ),
  PermissionInfo(
    code: Permissions.marketManage,
    description: 'Piyasa ve sektör ekleme, düzenleme, silme',
  ),
  PermissionInfo(
    code: Permissions.instrumentCreate,
    description: 'Varlık ekleme',
  ),
  PermissionInfo(
    code: Permissions.instrumentUpdate,
    description: 'Varlık düzenleme',
  ),
  PermissionInfo(
    code: Permissions.instrumentDelete,
    description: 'Varlık silme',
  ),
  PermissionInfo(
    code: Permissions.marketEventTrigger,
    description: 'Piyasa olayı tetikleme, simülatörü durdurma ve başlatma',
  ),
  PermissionInfo(
    code: Permissions.announcementCreate,
    description: 'Duyuru yayınlama',
  ),
  PermissionInfo(
    code: Permissions.announcementUpdate,
    description: 'Duyuru düzenleme',
  ),
  PermissionInfo(
    code: Permissions.announcementDelete,
    description: 'Duyuru silme',
  ),
  PermissionInfo(
    code: Permissions.reportRead,
    description: 'Raporları görüntüleme',
  ),
  PermissionInfo(code: Permissions.orderCreate, description: 'Emir verme'),
  PermissionInfo(
    code: Permissions.orderCancel,
    description: 'Kendi bekleyen emrini iptal etme',
  ),
  PermissionInfo(
    code: Permissions.portfolioRead,
    description: 'Kendi portföyünü, emirlerini ve işlem geçmişini görme',
  ),
  PermissionInfo(
    code: Permissions.leagueCreate,
    description: 'Lig kurma ve kendi ligini yönetme',
  ),
  PermissionInfo(
    code: Permissions.leagueJoin,
    description: 'Davet koduyla lige katılma ve ligden ayrılma',
  ),
  PermissionInfo(
    code: Permissions.leagueRead,
    description: 'Ligleri ve sıralamayı görme',
  ),
  PermissionInfo(
    code: Permissions.watchlistManage,
    description: 'İzleme listesi yönetme',
  ),
  PermissionInfo(
    code: Permissions.alertManage,
    description: 'Fiyat alarmı yönetme',
  ),
];

/// Dört rol, başlangıç eşlemesiyle: örnek kullanıcıların yetkileri.
List<Role> initialRoles() => [
  for (final (index, user) in [admin, marketManager, investor, viewer].indexed)
    Role(id: index + 1, code: user.roleCode, permissions: user.permissions),
];

/// Gelen istekleri kaydeder, kaydedilen listeyi sahte role uygular. [error]
/// doluysa hata verir, [gate] doluysa test onu tamamlayana kadar cevap vermez.
class FakeRoleRepository implements IRoleRepository {
  List<Role> roles = initialRoles();
  List<PermissionInfo> permissions = permissionInfos;
  ApiException? error;

  /// Sadece yetki kodlarının okunmasındaki hata.
  ApiException? permissionsError;

  /// Sadece kaydetmenin hatası.
  ApiException? writeError;

  /// Doluysa kaydedilen liste gönderilen değil budur.
  Set<String>? savedPermissions;
  Completer<void>? gate;

  int roleRequests = 0;
  int permissionRequests = 0;
  final updates = <({int roleId, List<String> codes})>[];

  Future<T> _answer<T>(T Function() value, [ApiException? ownError]) async {
    // Cevap istek anında belirlenir: test sonradan değiştirirse eski cevap gelir.
    final failure = ownError ?? error;
    final answer = failure == null ? value() : null;
    await gate?.future;
    if (failure != null) throw failure;
    return answer as T;
  }

  @override
  Future<List<Role>> getRoles() {
    roleRequests++;
    return _answer(() => roles);
  }

  @override
  Future<List<PermissionInfo>> getPermissions() {
    permissionRequests++;
    return _answer(() => permissions, permissionsError);
  }

  @override
  Future<Role> updatePermissions(int roleId, List<String> codes) {
    updates.add((roleId: roleId, codes: codes));
    return _answer(() {
      roles = [
        for (final role in roles)
          role.id == roleId
              ? Role(
                  id: role.id,
                  code: role.code,
                  permissions: savedPermissions ?? {...codes},
                )
              : role,
      ];
      return roles.firstWhere((role) => role.id == roleId);
    }, writeError);
  }
}
