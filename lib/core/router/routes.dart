// P03 – Sayfa yolları, P04 – giriş, kayıt, ana sayfa ve menü, P05 – piyasalar,
// P06 – emir ve portföy, P07 – ligler, P08 – izleme listeleri ve alarmlar,
// P09 – bildirimler, P10 – duyurular, profil ve ayarlar, P11 – kullanıcılar,
// P12 – roller, P13 – piyasa yönetimi, P14 – raporlar
import 'package:borsalig_mobile/models/order.dart';

/// Yol metinleri sadece burada durur, ekranlar sabitleri kullanır.
abstract final class Routes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const dashboard = '/dashboard';
  static const markets = '/markets';
  static const portfolio = '/portfolio';
  static const menu = '/menu';

  static const instrumentPattern = '/instruments/:id';
  static String instrument(int id) => '/instruments/$id';

  static const orderPattern = '/instruments/:id/order';

  /// Emir formu, yönü seçili açılır.
  static String order(int instrumentId, OrderSide side) =>
      '/instruments/$instrumentId/order?side=${side.code}';

  static const orderResult = '/orders/result';
  static const orders = '/orders';

  /// Emirlerim'in "İşlemler" sekmesi.
  static const trades = '/orders?tab=trades';

  static const leagues = '/leagues';

  /// [leagues] altındaki sayfa, alt menü görünür.
  static const leagueSubPattern = ':id';
  static String league(int id) => '/leagues/$id';

  static const joinLeague = '/leagues/join';
  static const newLeague = '/leagues/new';
  static const editLeaguePattern = '/leagues/:id/edit';
  static String editLeague(int id) => '/leagues/$id/edit';

  static const watchlists = '/watchlists';
  static const addToWatchlistPattern = '/instruments/:id/watchlist';
  static String addToWatchlist(int instrumentId) =>
      '/instruments/$instrumentId/watchlist';

  static const notifications = '/notifications';

  static const announcements = '/announcements';
  static const announcement = '/announcements/detail';
  static const newAnnouncement = '/announcements/new';

  /// Duyuru `extra` ile verilir.
  static const editAnnouncement = '/announcements/edit';

  static const profile = '/profile';
  static const changePassword = '/profile/password';
  static const settings = '/settings';

  static const users = '/users';
  static const newUser = '/users/new';
  static const userPattern = '/users/:id';
  static String user(int id) => '/users/$id';

  static const roles = '/roles';

  static const marketManagement = '/market-management';
  static const newInstrument = '/market-management/instruments/new';

  /// Varlık `extra` ile verilir.
  static const editInstrument = '/market-management/instruments/edit';

  static const reports = '/reports';

  static const alerts = '/alerts';
  static const newAlertPattern = '/instruments/:id/alert';
  static String newAlert(int instrumentId) =>
      '/instruments/$instrumentId/alert';
}
