// P06 – Testler için bütün veri repository'lerinin sahtesi, P07 – ligler,
// P08 – izleme listeleri ve alarmlar, P10 – duyurular ve rapor,
// P11 – kullanıcılar, P12 – roller, P13 – simülatör
import 'package:borsalig_mobile/providers/alert_providers.dart';
import 'package:borsalig_mobile/providers/announcement_providers.dart';
import 'package:borsalig_mobile/providers/instrument_providers.dart';
import 'package:borsalig_mobile/providers/league_providers.dart';
import 'package:borsalig_mobile/providers/market_providers.dart';
import 'package:borsalig_mobile/providers/order_providers.dart';
import 'package:borsalig_mobile/providers/portfolio_providers.dart';
import 'package:borsalig_mobile/providers/report_providers.dart';
import 'package:borsalig_mobile/providers/role_providers.dart';
import 'package:borsalig_mobile/providers/simulator_providers.dart';
import 'package:borsalig_mobile/providers/user_providers.dart';
import 'package:borsalig_mobile/providers/watchlist_providers.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import 'fake_alert_repository.dart';
import 'fake_announcement_repository.dart';
import 'fake_instrument_repository.dart';
import 'fake_league_repository.dart';
import 'fake_market_repository.dart';
import 'fake_order_repository.dart';
import 'fake_portfolio_repository.dart';
import 'fake_report_repository.dart';
import 'fake_role_repository.dart';
import 'fake_simulator_repository.dart';
import 'fake_user_repository.dart';
import 'fake_watchlist_repository.dart';
import 'test_market_data.dart';

/// Birden çok modülün verisini isteyen ekranlar için. Test, istediği
/// repository'nin alanlarını değiştirir.
class FakeBackend {
  final instruments = FakeInstrumentRepository(prices: pricePoints(60));
  final markets = FakeMarketRepository();
  final orders = FakeOrderRepository();
  final portfolios = FakePortfolioRepository();
  final leagues = FakeLeagueRepository();
  final watchlists = FakeWatchlistRepository();
  final alerts = FakeAlertRepository();
  final announcements = FakeAnnouncementRepository();
  final reports = FakeReportRepository();
  final users = FakeUserRepository();
  final roles = FakeRoleRepository();
  final simulator = FakeSimulatorRepository();

  /// BIST'i açar veya kapatır, diğer piyasalar kalır.
  void setBistOpen(bool isOpen) => markets.markets = [
    for (final item in markets.markets)
      item.code == 'BIST'
          ? market('BIST', name: item.name, isOpen: isOpen)
          : item,
  ];

  List<Override> get overrides => overridesWith();

  /// [orders] verilirse sahte emir repository'sinin yerine o kullanılır.
  List<Override> overridesWith({Override? orders}) => [
    instrumentRepositoryProvider.overrideWithValue(instruments),
    marketRepositoryProvider.overrideWithValue(markets),
    portfolioRepositoryProvider.overrideWithValue(portfolios),
    leagueRepositoryProvider.overrideWithValue(leagues),
    watchlistRepositoryProvider.overrideWithValue(watchlists),
    alertRepositoryProvider.overrideWithValue(alerts),
    announcementRepositoryProvider.overrideWithValue(announcements),
    reportRepositoryProvider.overrideWithValue(reports),
    userRepositoryProvider.overrideWithValue(users),
    roleRepositoryProvider.overrideWithValue(roles),
    simulatorRepositoryProvider.overrideWithValue(simulator),
    orders ?? orderRepositoryProvider.overrideWithValue(this.orders),
  ];
}
