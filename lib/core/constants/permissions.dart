// P03 – Yetki kodları
/// Backend'in `permissions[]` listesindeki 22 kod (06 bölüm 5).
abstract final class Permissions {
  static const userRead = 'USER_READ';
  static const userCreate = 'USER_CREATE';
  static const userUpdate = 'USER_UPDATE';
  static const userDelete = 'USER_DELETE';
  static const roleManage = 'ROLE_MANAGE';
  static const marketManage = 'MARKET_MANAGE';
  static const instrumentCreate = 'INSTRUMENT_CREATE';
  static const instrumentUpdate = 'INSTRUMENT_UPDATE';
  static const instrumentDelete = 'INSTRUMENT_DELETE';
  static const marketEventTrigger = 'MARKET_EVENT_TRIGGER';
  static const announcementCreate = 'ANNOUNCEMENT_CREATE';
  static const announcementUpdate = 'ANNOUNCEMENT_UPDATE';
  static const announcementDelete = 'ANNOUNCEMENT_DELETE';
  static const reportRead = 'REPORT_READ';
  static const orderCreate = 'ORDER_CREATE';
  static const orderCancel = 'ORDER_CANCEL';
  static const portfolioRead = 'PORTFOLIO_READ';
  static const leagueCreate = 'LEAGUE_CREATE';
  static const leagueJoin = 'LEAGUE_JOIN';
  static const leagueRead = 'LEAGUE_READ';
  static const watchlistManage = 'WATCHLIST_MANAGE';
  static const alertManage = 'ALERT_MANAGE';

  /// [anyOf] içindeki kodlardan biri yeter. Boşsa giriş yapmış herkes.
  static bool matches(Set<String> anyOf, Set<String> owned) =>
      anyOf.isEmpty || anyOf.any(owned.contains);
}
