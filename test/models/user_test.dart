// P04 – Kullanıcı modeli testleri
import 'package:borsalig_mobile/models/auth_result.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_users.dart';

void main() {
  test('FR-AUTH-12 kullanıcı bilgisi ve yetki kodları okunur', () {
    final user = User.fromJson(userJson(investor));
    expect(user.id, 12);
    expect(user.email, 'elif@example.com');
    expect(user.displayName, 'Elif Demir');
    expect(user.roleLabel, 'Yatırımcı');
    expect(user.permissions, investor.permissions);
  });

  test('FR-AUTH-12 dört rolün Türkçe adı vardır', () {
    String label(String code) =>
        User.fromJson({...userJson(viewer), 'role': code}).roleLabel;
    expect(label('ADMIN'), 'Admin');
    expect(label('MARKET_MANAGER'), 'Piyasa Yöneticisi');
    expect(label('INVESTOR'), 'Yatırımcı');
    expect(label('VIEWER'), 'İzleyici');
  });

  test('NFR-API-03 bilinmeyen rol ve alan uygulamayı çökertmez', () {
    final user = User.fromJson({
      ...userJson(viewer),
      'role': 'AUDITOR',
      'yeniAlan': {'x': 1},
      'permissions': ['LEAGUE_READ', 'YENI_KOD'],
    });
    expect(user.roleLabel, 'AUDITOR');
    expect(user.permissions, {'LEAGUE_READ', 'YENI_KOD'});
  });

  test('FR-AUTH-05 giriş cevabından token ve kullanıcı okunur', () {
    final result = AuthResult.fromJson({
      'token': 'token-1',
      'expiresAt': 'okunmayan bir değer',
      'user': userJson(investor),
    });
    expect(result.token, 'token-1');
    expect(result.user.displayName, 'Elif Demir');
  });
}
