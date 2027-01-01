// P12 – Rol ve yetki modelleri testleri
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/models/permission_group.dart';
import 'package:borsalig_mobile/models/permission_info.dart';
import 'package:borsalig_mobile/models/role.dart';
import 'package:borsalig_mobile/models/role_settings.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_role_repository.dart';
import '../support/test_users.dart';

/// Uygulamadaki bütün sabitler: Admin ile Yatırımcı birlikte 22 kodu kapsar.
final _allCodes = {...admin.permissions, ...investor.permissions};

const _newCode = PermissionInfo(code: 'AUDIT_READ', description: 'Denetim');

void main() {
  test('FR-ROLE-01 rolün kodu, Türkçe adı ve yetkileri okunur', () {
    final role = Role.fromJson(const {
      'id': 3,
      'name': 'INVESTOR',
      'permissions': ['ORDER_CREATE', 'PORTFOLIO_READ'],
    });
    expect((role.id, role.code, role.label), (3, 'INVESTOR', 'Yatırımcı'));
    expect(role.permissions, {
      Permissions.orderCreate,
      Permissions.portfolioRead,
    });
  });

  test('NFR-API-03 bilinmeyen rol ve alan uygulamayı çökertmez', () {
    final role = Role.fromJson(const {
      'id': 9,
      'name': 'AUDITOR',
      'permissions': <dynamic>[],
      'yeniAlan': 1,
    });
    expect(role.label, 'AUDITOR');
    expect(role.permissions, isEmpty);
  });

  test('FR-ROLE-02 yetki kodunun açıklaması okunur', () {
    final info = PermissionInfo.fromJson(const {
      'code': 'ORDER_CREATE',
      'description': 'Emir verme',
    });
    expect((info.code, info.description), ('ORDER_CREATE', 'Emir verme'));
  });

  test('FR-ROLE-02 22 kodun her biri tek bir gruptadır', () {
    expect(_allCodes, hasLength(22));
    final grouped = [
      for (final group in PermissionGroup.values) ...group.codes,
    ];
    expect(grouped, hasLength(22));
    expect(grouped.toSet(), _allCodes);
    for (final group in PermissionGroup.values) {
      for (final code in group.codes) {
        expect(PermissionGroup.of(code), group, reason: code);
      }
    }
  });

  test('FR-ROLE-02 grupların sırası, adı ve sayısı', () {
    expect(
      [
        for (final group in PermissionGroup.values)
          (group.label, group.codes.length),
      ],
      [
        ('Kullanıcı', 5),
        ('Piyasa', 5),
        ('Emir ve portföy', 3),
        ('Lig', 3),
        ('Diğer', 6),
      ],
    );
  });

  test('FR-ROLE-02 backend\'in yeni kodu "Diğer"in sonundadır', () {
    expect(PermissionGroup.of(_newCode.code), PermissionGroup.other);
    final settings = RoleSettings(
      roles: initialRoles(),
      permissions: [...permissionInfos, _newCode],
    );
    final codes = [
      for (final info in settings.permissionsIn(PermissionGroup.other))
        info.code,
    ];
    expect(codes, [...PermissionGroup.other.codes, _newCode.code]);
  });

  test('FR-ROLE-03 gönderilecek liste seçimin tamamıdır, sırası '
      'açıklamalarınkidir', () {
    final settings = RoleSettings(
      roles: initialRoles(),
      permissions: permissionInfos,
    );
    expect(
      settings.ordered({
        Permissions.alertManage,
        // Açıklaması gelmeyen kod da gider, yoksa rolden silinirdi.
        'AUDIT_READ',
        Permissions.userRead,
      }),
      [Permissions.userRead, Permissions.alertManage, 'AUDIT_READ'],
    );
    expect(settings.ordered(const {}), isEmpty);
  });
}
