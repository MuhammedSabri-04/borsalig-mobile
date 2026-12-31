// P03 – Sayfa yolları, P04 – giriş, kayıt, ana sayfa ve menü, P05 – piyasalar,
// P06 – emir ve portföy, P07 – ligler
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
}
