// P12 – Yetki grupları
import 'package:borsalig_mobile/core/constants/permissions.dart';

/// Roller ekranındaki beş grup. Hangi kodun hangi grupta olduğunu sadece
/// burası bilir.
enum PermissionGroup {
  user('Kullanıcı', {
    Permissions.userRead,
    Permissions.userCreate,
    Permissions.userUpdate,
    Permissions.userDelete,
    Permissions.roleManage,
  }),
  market('Piyasa', {
    Permissions.marketManage,
    Permissions.instrumentCreate,
    Permissions.instrumentUpdate,
    Permissions.instrumentDelete,
    Permissions.marketEventTrigger,
  }),
  order('Emir ve portföy', {
    Permissions.orderCreate,
    Permissions.orderCancel,
    Permissions.portfolioRead,
  }),
  league('Lig', {
    Permissions.leagueCreate,
    Permissions.leagueJoin,
    Permissions.leagueRead,
  }),
  other('Diğer', {
    Permissions.announcementCreate,
    Permissions.announcementUpdate,
    Permissions.announcementDelete,
    Permissions.reportRead,
    Permissions.watchlistManage,
    Permissions.alertManage,
  });

  const PermissionGroup(this.label, this.codes);

  final String label;
  final Set<String> codes;

  /// Backend'in sonradan eklediği, uygulamanın tanımadığı kod "Diğer"dedir.
  static PermissionGroup of(String code) => values.firstWhere(
    (group) => group.codes.contains(code),
    orElse: () => other,
  );
}
