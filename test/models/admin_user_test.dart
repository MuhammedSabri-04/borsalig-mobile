// P11 – Kullanıcı yönetimi model testleri
import 'package:borsalig_mobile/models/admin_user.dart';
import 'package:borsalig_mobile/models/role_name.dart';
import 'package:borsalig_mobile/models/user_filter.dart';
import 'package:flutter_test/flutter_test.dart';

const _json = {
  'id': 31,
  'email': 'onur@example.com',
  'displayName': 'Onur Çelik',
  'role': 'INVESTOR',
  'active': true,
  'createdAt': '2026-12-15T13:22:00',
};

void main() {
  test('FR-USR-02 hesabın bütün alanları okunur', () {
    final user = AdminUser.fromJson(_json);
    expect(user.id, 31);
    expect(user.email, 'onur@example.com');
    expect(user.displayName, 'Onur Çelik');
    expect((user.roleCode, user.roleLabel), ('INVESTOR', 'Yatırımcı'));
    expect(user.isActive, isTrue);
    expect(user.createdAt, DateTime(2026, 12, 15, 13, 22));
    expect(AdminUser.fromJson({..._json, 'active': false}).isActive, isFalse);
  });

  test('NFR-API-03 bilinmeyen rol ve alan uygulamayı çökertmez', () {
    final user = AdminUser.fromJson({
      ..._json,
      'role': 'AUDITOR',
      'yeniAlan': {'x': 1},
    });
    expect(user.roleLabel, 'AUDITOR');
    expect(RoleName.fromCode(user.roleCode), isNull);
  });

  test('FR-USR-03 dört rolün sırası, kodu, adı ve açıklaması', () {
    expect(
      [for (final role in RoleName.values) (role.code, role.label)],
      [
        ('INVESTOR', 'Yatırımcı'),
        ('VIEWER', 'İzleyici'),
        ('MARKET_MANAGER', 'Piyasa Yöneticisi'),
        ('ADMIN', 'Admin'),
      ],
    );
    expect(
      [for (final role in RoleName.values) role.description],
      [
        'Emir verir, lig kurar ve katılır',
        'Sadece görür, işlem yapamaz',
        'Varlık, piyasa olayı ve duyuru yönetir',
        'Her şeyi yönetir, emir vermez',
      ],
    );
  });

  test('FR-MOB-14 içeriği aynı olan iki süzgeç eşittir', () {
    const filter = UserFilter(query: 'onur', roleCode: 'VIEWER');
    final same = const UserFilter().withRole('VIEWER').withQuery('onur');
    expect(same, filter);
    expect(same.hashCode, filter.hashCode);
    expect(filter.withQuery(''), isNot(filter));
    expect(filter.withRole(null), isNot(filter));
    expect(filter.withRole(null).roleCode, isNull);
  });
}
