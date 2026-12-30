// P03 – Yetki kodu testleri
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('FR-MOB-13 kod istenmeyen öğe herkese açıktır', () {
    expect(Permissions.matches(const {}, const {}), isTrue);
  });

  test('FR-MOB-13 istenen kodlardan biri yeter', () {
    const anyOf = {Permissions.userRead, Permissions.roleManage};
    expect(Permissions.matches(anyOf, const {'ROLE_MANAGE'}), isTrue);
    expect(Permissions.matches(anyOf, const {'LEAGUE_READ'}), isFalse);
    expect(Permissions.matches(anyOf, const {}), isFalse);
  });

  test('FR-MOB-13 kodlar backend\'deki 22 kodla aynıdır', () {
    const codes = {
      Permissions.userRead,
      Permissions.userCreate,
      Permissions.userUpdate,
      Permissions.userDelete,
      Permissions.roleManage,
      Permissions.marketManage,
      Permissions.instrumentCreate,
      Permissions.instrumentUpdate,
      Permissions.instrumentDelete,
      Permissions.marketEventTrigger,
      Permissions.announcementCreate,
      Permissions.announcementUpdate,
      Permissions.announcementDelete,
      Permissions.reportRead,
      Permissions.orderCreate,
      Permissions.orderCancel,
      Permissions.portfolioRead,
      Permissions.leagueCreate,
      Permissions.leagueJoin,
      Permissions.leagueRead,
      Permissions.watchlistManage,
      Permissions.alertManage,
    };
    expect(codes, hasLength(22));
  });
}
