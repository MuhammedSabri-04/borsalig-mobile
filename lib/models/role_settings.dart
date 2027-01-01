// P12 – Roller ekranının verisi
import 'package:borsalig_mobile/models/permission_group.dart';
import 'package:borsalig_mobile/models/permission_info.dart';
import 'package:borsalig_mobile/models/role.dart';

/// Ekranın iki cevabı birlikte.
class RoleSettings {
  const RoleSettings({required this.roles, required this.permissions});

  final List<Role> roles;
  final List<PermissionInfo> permissions;

  /// Grubun kodları backend'in sırasıyla. Yeni eklenen kod en sondadır.
  List<PermissionInfo> permissionsIn(PermissionGroup group) => [
    for (final permission in permissions)
      if (PermissionGroup.of(permission.code) == group) permission,
  ];

  /// Backend'e gidecek liste: [codes]'un tamamı, açıklamaların sırasıyla.
  /// Açıklaması olmayan kod sona eklenir, eksik giderse rolden silinirdi.
  List<String> ordered(Set<String> codes) {
    final known = [
      for (final permission in permissions)
        if (codes.contains(permission.code)) permission.code,
    ];
    return [...known, ...codes.difference(known.toSet())];
  }

  RoleSettings withRole(Role saved) => RoleSettings(
    roles: [for (final role in roles) role.id == saved.id ? saved : role],
    permissions: permissions,
  );
}
