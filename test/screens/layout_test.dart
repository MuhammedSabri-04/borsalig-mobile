// P04 – Ekranların ölçü ve kontrast testleri, P05 – Piyasalar ve varlık detayı,
// P06 – emir ve portföy ekranları, P07 – lig ekranları, P08 – izleme listeleri
// ve alarmlar, P09 – bildirimler ve rozet, P09B – bildirim silme, P10 – ana
// sayfa, duyurular, profil ve ayarlar, P11 – kullanıcı yönetimi, P12 – roller,
// P13 – piyasa yönetimi, P14 – raporlar, P15 – tablet ölçüsü
import 'dart:async';
import 'dart:math';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/core/theme/app_theme.dart';
import 'package:borsalig_mobile/models/instrument.dart';
import 'package:borsalig_mobile/models/league.dart';
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/models/price_point.dart';
import 'package:borsalig_mobile/models/report.dart';
import 'package:borsalig_mobile/models/sector.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/models/watchlist.dart';
import 'package:borsalig_mobile/providers/notification_providers.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/screens/dashboard/home_section.dart';
import 'package:borsalig_mobile/screens/dashboard/management_section.dart';
import 'package:borsalig_mobile/screens/markets/market_filter.dart';
import 'package:borsalig_mobile/screens/menu/menu_items.dart';
import 'package:borsalig_mobile/screens/notifications/notification_row.dart';
import 'package:borsalig_mobile/screens/reports/report_charts.dart';
import 'package:borsalig_mobile/screens/trading/order_result_screen.dart';
import 'package:borsalig_mobile/widgets/app_tabs.dart';
import 'package:borsalig_mobile/widgets/app_text_field.dart';
import 'package:borsalig_mobile/widgets/rank_row.dart';
import 'package:borsalig_mobile/widgets/row_menu.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/fake_alert_repository.dart';
import '../support/fake_announcement_repository.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_backend.dart';
import '../support/fake_instrument_repository.dart';
import '../support/fake_notification_repository.dart';
import '../support/fake_settings_storage.dart';
import '../support/fake_user_repository.dart';
import '../support/fake_watchlist_repository.dart';
import '../support/pump_app.dart';
import '../support/pump_session.dart';
import '../support/test_league_data.dart';
import '../support/test_market_data.dart';
import '../support/test_portfolio_data.dart';
import '../support/test_users.dart';

/// Ekranı açmak için uygulama açıldıktan sonra yapılacaklar.
typedef _Steps = Future<void> Function(WidgetTester tester);

class _Case {
  const _Case({
    required this.repository,
    required this.signedIn,
    required this.steps,
    required this.text,
    this.overrides = _marketOverrides,
    this.notifications,
  });

  final FakeAuthRepository Function() repository;
  final bool signedIn;
  final _Steps? steps;

  /// Ekranın açıldığını gösteren metin.
  final String text;
  final List<Override> Function() overrides;

  /// Verilmezse bildirim ve rozet yoktur.
  final FakeNotificationRepository Function()? notifications;
}

/// Piyasa ekranlarının verisi. [error] varlıkları, [marketError] süzgeci,
/// [pricesError] sadece grafiği bozar.
List<Override> _marketOverrides({
  List<Instrument>? instruments,
  List<PricePoint>? prices,
  ApiException? error,
  ApiException? marketError,
  ApiException? pricesError,
}) {
  final backend = FakeBackend();
  backend.instruments
    ..instruments = instruments ?? backend.instruments.instruments
    ..prices = prices ?? backend.instruments.prices
    ..error = error
    ..pricesError = pricesError;
  backend.markets.error = marketError;
  return backend.overrides;
}

/// Adın ve fiyatın en uzun hâlleri: 100 karakter ad, 6 harf sembol.
/// Piyasalar'da sadece aktif varlıklar gelir.
List<Instrument> _longInstruments({bool active = true}) => [
  for (final item in instruments)
    instrument(
      item.id,
      item.symbol,
      name: 'Uzun adlı varlık ' * 6,
      marketCode: item.marketCode,
      price: 95000.1234,
      active: active,
    ),
];

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Menü, dar ekranda altta etiketiyle, geniş ekranda yanda simgesiyledir.
Future<void> _openMenu(WidgetTester tester) =>
    _tap(tester, find.byIcon(Icons.menu));

Future<void> _openMarkets(WidgetTester tester) =>
    _tap(tester, find.byIcon(Icons.show_chart));

Future<void> _openPortfolio(WidgetTester tester) =>
    _tap(tester, find.byIcon(Icons.work_outline));

Future<void> _openDetail(WidgetTester tester) async {
  await _openMarkets(tester);
  await _tap(tester, find.text('AAPL'));
}

/// Uygulamanın üstüne [route] sayfasını açar.
_Steps _open(String route, {Object? extra}) => (tester) async {
  unawaited(
    GoRouter.of(tester.element(find.byType(Scaffold).last))
        .push(route, extra: extra),
  );
  await tester.pumpAndSettle();
};

/// 100 karakterlik lig adı ve sekiz haneli tutarlar.
final _longLeague = leaguePortfolio(20, name: '${'Uzun adlı lig ' * 7}ve');

List<Override> _longTradingOverrides({OrderStatus? status}) {
  final backend = FakeBackend()..setBistOpen(false);
  const large = 99999999.99;
  const reason =
      'Yetersiz bakiye: kullanılabilir nakit bu alıma yetmiyor, '
      'bekleyen emirler de nakdi bloke eder';
  backend.portfolios
    ..portfolios = [_longLeague, personal]
    ..trades = [
      trade(
        1,
        symbol: 'KRDMD',
        quantity: 999999,
        price: large,
        commission: large,
      ),
    ]
    ..details[_longLeague.id] = portfolio(
      _longLeague.id,
      cashBalance: -large,
      reservedCash: large,
      availableCash: large,
      holdingsValue: large,
      totalValue: large,
      profitLoss: -large,
      holdings: [
        holding(
          1,
          'KRDMD',
          quantity: 999999,
          reserved: 99999,
          avgCost: 95000.1234,
          currentPrice: 95000.1234,
          marketValue: large,
          profitLoss: large,
          profitLossPercent: 1234.56,
        ),
      ],
    );
  backend.orders
    ..createError = const ApiException(status: 422, message: reason)
    ..orders = [
      for (final (id, status) in OrderStatus.values.indexed)
        order(
          id,
          portfolioId: _longLeague.id,
          symbol: 'KRDMD',
          status: status,
          quantity: 999999,
          price: 95000.1234,
          commission: large,
          reservedAmount: large,
          rejectReason: reason,
        ),
    ];
  return backend.overrides;
}

/// 50 karakterlik ad ve sekiz haneli tutarlar.
final _longName = '${'Uzun adlı lig ' * 3}deneme 1';
const _largeAmount = 99999999.99;

/// Kullanıcının kurduğu, pasif piyasalı ve uzun adlı lig.
League _longOwnLeague({String status = 'PENDING', String? role = 'OWNER'}) =>
    league(
      campusId,
      name: _longName,
      status: status,
      role: role,
      startingBalance: _largeAmount,
      markets: const [
        LeagueMarket(code: 'BIST', name: 'Borsa İstanbul'),
        LeagueMarket(code: 'OLD', name: 'Uzun adlı ve pasif bir piyasa daha'),
      ],
      members: [
        member(investor.id, _longName, role: 'OWNER'),
        member(15, _longName),
      ],
    );

/// 50 karakterlik liste adı.
final _longListName = '${'Uzun adlı liste ' * 3}12';

/// Uzun adlı on liste, pasif ve en uzun sembollü varlıklar, en geniş hedefler
/// ve kapalı piyasa.
List<Override> _watchlistOverrides({ApiException? writeError}) {
  final backend = FakeBackend()..setBistOpen(false);
  backend.instruments.instruments = _longInstruments(active: false);
  backend.watchlists
    ..writeError = writeError
    ..lists = [
      Watchlist(
        id: 1,
        name: _longListName,
        items: [
          for (final (index, symbol) in ['W' * 20, 'USDTRY'].indexed)
            WatchlistItem(
              instrumentId: 50 + index,
              symbol: symbol,
              name: 'Uzun adlı varlık ' * 6,
              currentPrice: index == 0 ? 95000.1234 : 43.5,
              active: index == 1,
            ),
        ],
      ),
      watchlist(2, 'Favoriler', ['THYAO']),
      for (var i = 3; i <= 10; i++) watchlist(i, 'Liste $i'),
    ];
  backend.alerts
    ..writeError = writeError
    ..alerts = [
      alert(1, symbol: 'W' * 20, targetPrice: 9999999999.9999),
      alert(2, condition: 'BELOW', triggeredAt: DateTime(2026, 12, 24, 14)),
    ];
  return backend.overrides;
}

/// Dört tür ve bilinmeyen tür, en uzun başlık ve metin, üç haneli sayı.
FakeNotificationRepository _manyNotifications() => FakeNotificationRepository(
  notifications: [
    for (final (index, type) in [
      'PRICE_ALERT',
      'ORDER_FILLED',
      'ORDER_REJECTED',
      'LEAGUE_FINISHED',
      'SEASON_STARTED',
    ].indexed)
      notification(
        index + 1,
        type: type,
        title: 'Uzun başlıklı bildirim ${'W' * 20} ' * 2,
        body: 'Uzun metinli bildirim ${'W' * 20} ' * 5,
        isRead: index.isOdd,
        createdAt: DateTime(2026, 12, 24 - index),
      ),
  ],
)..unreadCount = 12345;

/// İlk satır kaydırılmıştır, silme cevabı gelmez.
Future<void> _swipeNotification(WidgetTester tester) async {
  await _open(Routes.notifications)(tester);
  final first = find.byType(NotificationRow).first;
  final container = ProviderScope.containerOf(tester.element(first));
  (container.read(
    notificationRepositoryProvider,
  ) as FakeNotificationRepository).gate = Completer<void>();
  await tester.fling(first, const Offset(-200, 0), 1000);
  await tester.pumpAndSettle();
}

const _notifications = 'Bildirimler, uzun metin';
const _nameDialog = 'Liste adı penceresi';
const _alertForm = 'Alarm kur';

List<Override> _leagueOverrides({
  String status = 'PENDING',
  String? role = 'OWNER',
  ApiException? writeError,
}) {
  final backend = FakeBackend();
  backend.portfolios.portfolios = [personal, campusLeague];
  backend.leagues
    ..writeError = writeError
    ..leagues = [_longOwnLeague(status: status, role: role)]
    ..ranking = [
      for (final (index, amount) in [
        _largeAmount,
        _largeAmount,
        -_largeAmount,
        -_largeAmount,
      ].indexed)
        rank(
          index + 1,
          userId: index == 1 ? investor.id : null,
          name: _longName,
          totalValue: _largeAmount,
          profitLoss: amount,
        ),
      rank(100, name: _longName),
    ];
  return backend.overrides;
}

/// 50 karakterlik ad, baştan sona harf.
final _longDisplayName = '${'Abdurrahman Müşerref ' * 2}Yıldırım';

final _longAnnouncement = announcement(
  1,
  title: 'Uzun başlıklı duyuru ${'W' * 20} ' * 2 + 'on altı karakter',
  body: 'Uzun metinli duyuru ${'W' * 30}\n\n' * 6,
  updatedAt: DateTime(2026, 12, 25),
);

/// Ana sayfanın bütün bölümleri: en uzun adlar, en geniş tutarlar.
List<Override> _homeOverrides({ApiException? error}) {
  final backend = FakeBackend();
  backend.leagues
    ..error = error
    ..leagues = [
      for (final id in [campusId, 120, 119])
        league(id, name: '$_longName $id'.substring(0, 50), status: 'ACTIVE'),
    ]
    ..ranking = [
      for (final (index, amount) in [
        _largeAmount,
        -_largeAmount,
        _largeAmount,
      ].indexed)
        rank(
          index + 99,
          userId: index == 1 ? investor.id : null,
          name: _longDisplayName,
          totalValue: _largeAmount,
          profitLoss: amount,
        ),
    ];
  backend.portfolios
    ..error = error
    ..details[personal.id] = portfolio(
      personal.id,
      totalValue: _largeAmount,
      profitLoss: -_largeAmount,
      availableCash: _largeAmount,
    );
  backend.watchlists
    ..error = error
    ..lists = [
      watchlist(1, 'Favoriler', ['THYAO', 'AKBNK', 'BTC', 'USDTRY', 'AAPL']),
    ];
  backend.markets.error = error;
  backend.reports
    ..error = error
    ..report = const Report(
      activeUserCount: 9999,
      activeLeagueCount: 999,
      todayTradeCount: 9999999,
      todayVolume: 9999999999.99,
      topInstruments: [],
      volumeByMarket: [],
    );
  backend.announcements
    ..error = error
    ..announcements = [_longAnnouncement, ...manyAnnouncements(30)];
  return backend.overrides;
}

/// Ana sayfanın sonuna iner. Bir bölümün başlığı kesik kalmasın diye en yakın
/// başlığa geri çıkar: kesik bağlantı 48 dp'den küçük ölçülürdü.
Future<void> _scrollHomeToEnd(WidgetTester tester) async {
  // Yatayda yan menünün de kaydırma alanı vardır.
  final page = find.descendant(
    of: find.byType(DashboardScreen),
    matching: find.byType(SingleChildScrollView),
  );
  await tester.drag(page, const Offset(0, -5000));
  await tester.pumpAndSettle();
  final top = tester.getTopLeft(page).dy;
  final headers = find.byType(HomeSectionHeader).evaluate();
  final passed = headers.where((header) {
    final box = header.renderObject! as RenderBox;
    return box.localToGlobal(Offset.zero).dy < top;
  });
  await Scrollable.ensureVisible(passed.last);
  await tester.pumpAndSettle();
}

/// 50 karakterlik ad ve 254 karakterlik e-postayla dört rol ve tanınmayan rol;
/// yönetenin kendi hesabı en alttadır.
List<Override> _userOverrides({
  ApiException? writeError,
  Completer<void>? writeGate,
}) {
  final backend = FakeBackend();
  backend.users
    ..writeError = writeError
    ..writeGate = writeGate
    ..users = [
      for (final (index, role) in [
        'INVESTOR',
        'VIEWER',
        'MARKET_MANAGER',
        'ADMIN',
        'AUDITOR',
      ].indexed)
        adminUser(
          30 - index,
          name: _longDisplayName,
          email: '${'uzun.adres.' * 22}@example.com',
          role: role,
          isActive: index.isEven,
        ),
      adminUser(admin.id, name: admin.displayName, role: 'ADMIN'),
    ];
  return backend.overrides;
}

/// 20 harf sembol, 100 karakter ad ve milyonluk fiyat (BTC gibi). Uzun adlı
/// sektörde, aktif ve pasif.
const _longSector = 'Gıda, içecek ve tütün ürünleri perakende ticareti';
final _longManaged = [
  for (final active in [true, false])
    instrument(
      active ? 1 : 2,
      (active ? 'W' : 'M') * 20,
      name: '${'Uzun adlı varlık ' * 5}on beş karakter',
      sectorId: 9,
      sectorName: _longSector,
      price: 9999999.9999,
      active: active,
    ),
];

List<Override> _managementOverrides({
  ApiException? readError,
  ApiException? writeError,
}) {
  final backend = FakeBackend();
  backend.instruments
    ..instruments = [..._longManaged, ...instruments]
    ..writeError = writeError;
  backend.markets
    ..sectors = const [Sector(id: 9, name: _longSector), ...sectors]
    ..error = readError;
  backend.simulator
    ..error = readError
    ..writeError = writeError;
  backend.announcements
    ..announcements = [_longAnnouncement, ...manyAnnouncements(3)]
    ..writeError = writeError;
  return backend.overrides;
}

/// Piyasa yönetimi'nin [label] sekmesi.
_Steps _openManagementTab(String label) => (tester) async {
  await _open(Routes.marketManagement)(tester);
  await _tap(tester, find.text(label));
};

/// Alan, yazdıktan sonraki karede kendini görünür yere kaydırır.
Future<void> _enter(WidgetTester tester, int index, String text) async {
  await tester.enterText(find.byType(TextFormField).at(index), text);
  await tester.pumpAndSettle();
}

const _managedInstruments = 'Piyasa yönetimi, varlıklar';
const _marketEvent = 'Piyasa olayı, bütün hatalar';
const _newInstrument = 'Varlık ekle, bütün hatalar';
const _editInstrument = 'Varlık düzenle, kutudaki hata';
const _newAnnouncement = 'Duyuru yaz, bütün hatalar';
const _editAnnouncement = 'Duyuru düzenle, kutudaki hata';

/// Üç öğe, biri dar sütunda iki satıra inen adla.
const _managementItems = [
  MenuItem(
    section: MenuSection.management,
    label: 'Kullanıcılar',
    icon: Icons.people_outline,
    route: '/users',
    anyOf: {Permissions.userRead},
  ),
  MenuItem(
    section: MenuSection.management,
    label: 'Roller ve yetkiler',
    icon: Icons.shield_outlined,
    route: '/roles',
    anyOf: {Permissions.roleManage},
  ),
  MenuItem(
    section: MenuSection.management,
    label: 'Raporlar',
    icon: Icons.bar_chart,
    route: '/reports',
    anyOf: {Permissions.reportRead},
  ),
];

const _homeInvestor = 'Ana sayfa, Yatırımcı';
const _users = 'Kullanıcılar, uzun metin';
const _userForm = 'Kullanıcı ekle, bütün hatalar';
const _adminRole = 'Roller, Admin';
const _passwordForm = 'Şifre değiştir, bütün hatalar';
const _profile = 'Profil, ad hatası';

const _report = 'Raporlar, uzun metin';

/// Raporun en uzun hâlleri: 20 harf sembol, milyarlık hacim, adı bilinen dört
/// piyasa ve listede olmayan bir piyasa.
List<Override> _reportOverrides({bool empty = false}) {
  final backend = FakeBackend();
  backend.reports.report = Report(
    activeUserCount: 1234567,
    activeLeagueCount: 12345,
    todayTradeCount: empty ? 0 : 9999999,
    todayVolume: empty ? 0 : 1234567890.12,
    topInstruments: [
      if (!empty)
        for (final (symbol, count) in [
          ('W' * 20, 9999999),
          ('USDTRY', 7654321),
          ('THYAO', 1000),
          ('BTC', 21),
          ('ETH', 1),
        ])
          TopInstrument(symbol: symbol, tradeCount: count),
    ],
    volumeByMarket: [
      if (!empty)
        for (final code in ['BIST', 'CRYPTO', 'FX', 'NASDAQ', 'W' * 20])
          MarketVolume(marketCode: code, volume: 1234567890.12),
    ],
  );
  return backend.overrides;
}

_Steps _go(String route) => (tester) async {
  GoRouter.of(tester.element(find.byType(Scaffold).last)).go(route);
  await tester.pumpAndSettle();
};

const _leagueForm = 'Lig oluştur, bütün hatalar';
const _joinError = 'Koduyla katıl, hata';

const _longWait = 'Açılış, uzun bekleme';
const _longMarkets = 'Piyasalar, uzun metin';
const _longOrder = 'Emir ver, uzun metin ve hata';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');

const _error = ApiException(
  message: 'Sunucuya ulaşılamadı, internet bağlantını kontrol et',
);

final _cases = <String, _Case>{
  'Açılış': _Case(
    repository: () => FakeAuthRepository()..gate = Completer(),
    signedIn: true,
    steps: null,
    text: 'Sunucuya bağlanılıyor',
  ),
  _longWait: _Case(
    repository: () => FakeAuthRepository()..gate = Completer(),
    signedIn: true,
    steps: (tester) => tester.pump(const Duration(seconds: 11)),
    text: 'Sunucu uyanıyor, bu 1–2 dakika sürebilir.',
  ),
  'Açılış hatası': _Case(
    repository: () => FakeAuthRepository()..error = _error,
    signedIn: true,
    steps: null,
    text: 'Tekrar dene',
  ),
  'Giriş': _Case(
    repository: FakeAuthRepository.new,
    signedIn: false,
    steps: null,
    text: 'Hesabın yok mu?',
  ),
  'Giriş hatası': _Case(
    repository: () => FakeAuthRepository()..error = _error,
    signedIn: false,
    steps: (tester) async {
      await tester.enterText(find.byType(TextFormField).first, 'e@example.com');
      await tester.enterText(find.byType(TextFormField).last, 'ornek-sifre');
      await _tap(tester, find.widgetWithText(FilledButton, 'Giriş yap'));
    },
    text: _error.message,
  ),
  'Kayıt': _Case(
    repository: FakeAuthRepository.new,
    signedIn: false,
    steps: (tester) => _tap(tester, find.text('Kayıt ol')),
    text: 'Zaten hesabın var mı?',
  ),
  'Kayıt hatası': _Case(
    repository: FakeAuthRepository.new,
    signedIn: false,
    steps: (tester) async {
      await _tap(tester, find.text('Kayıt ol'));
      await _tap(tester, find.widgetWithText(FilledButton, 'Kayıt ol'));
    },
    text: 'Görünen ad boş olamaz',
  ),
  'Ana sayfa, boş': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: null,
    text: 'Takip listen boş.',
  ),
  _homeInvestor: _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: null,
    text: 'Diğer liglerin',
    overrides: _homeOverrides,
  ),
  'Ana sayfa, Admin': _Case(
    repository: () => FakeAuthRepository(user: admin),
    signedIn: true,
    steps: null,
    text: 'hacim',
    overrides: _homeOverrides,
  ),
  'Ana sayfa, bölüm hataları': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: null,
    text: 'Liglerin',
    overrides: () => _homeOverrides(error: _error),
  ),
  'Ana sayfa, alt bölümler': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _scrollHomeToEnd,
    text: 'Tümünü gör',
    overrides: _homeOverrides,
  ),
  _report: _Case(
    repository: () => FakeAuthRepository(user: marketManager),
    signedIn: true,
    steps: _open(Routes.reports),
    text: 'Bugün en çok işlem gören varlıklar',
    overrides: _reportOverrides,
  ),
  'Raporlar, işlem yok': _Case(
    repository: () => FakeAuthRepository(user: marketManager),
    signedIn: true,
    steps: _open(Routes.reports),
    text: 'Bugün henüz işlem yok',
    overrides: () => _reportOverrides(empty: true),
  ),
  'Duyurular': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _open(Routes.announcements),
    text: _longAnnouncement.title,
    overrides: _homeOverrides,
  ),
  'Duyuru detayı': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _open(Routes.announcement, extra: _longAnnouncement),
    text: 'Duyuru',
  ),
  _profile: _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.profile)(tester);
      await tester.enterText(find.byType(TextFormField), ' ');
      await _tap(tester, find.widgetWithText(FilledButton, 'Kaydet'));
    },
    text: 'Görünen ad boş olamaz',
  ),
  'Profil, kutudaki hata': _Case(
    repository: () => FakeAuthRepository()..profileError = _error,
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.profile)(tester);
      await tester.enterText(find.byType(TextFormField), _longDisplayName);
      await _tap(tester, find.widgetWithText(FilledButton, 'Kaydet'));
    },
    text: _error.writeMessage,
  ),
  _passwordForm: _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.changePassword)(tester);
      await tester.enterText(find.byType(TextFormField).last, 'baska');
      await _tap(tester, find.widgetWithText(FilledButton, 'Şifreyi değiştir'));
      // Yatayda sayfa kaymıştır, kesik kalan simge küçük ölçülürdü.
      await tester.ensureVisible(find.byType(AppTextField).first);
    },
    text: 'Şifreler aynı değil',
  ),
  'Ayarlar': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _open(Routes.settings),
    text: 'Fiyatlar ne sıklıkla yenilensin?',
  ),
  'Çıkış diyaloğu': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.profile)(tester);
      await _tap(tester, find.text('Çıkış yap'));
    },
    text: 'Çıkış yapılsın mı?',
  ),
  'Menü': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _openMenu,
    text: 'Emirlerim',
  ),
  'Piyasalar': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _openMarkets,
    text: 'Tüm sektörler',
  ),
  _longMarkets: _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: (tester) async {
      await _openMarkets(tester);
      await _tap(tester, find.widgetWithText(InkWell, 'CRYPTO').first);
    },
    text: 'Kripto para piyasası: Gün boyu açık',
    overrides: () => _marketOverrides(instruments: _longInstruments()),
  ),
  'Piyasalar, boş': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _openMarkets,
    text: 'Aramana uyan varlık yok',
    overrides: () => _marketOverrides(instruments: const []),
  ),
  'Piyasalar, hata': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _openMarkets,
    text: 'Süzgeç okunamadı',
    overrides: () => _marketOverrides(error: _offline, marketError: _offline),
  ),
  'Varlık detayı': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _openDetail,
    text: 'NASDAQ kapalı',
  ),
  'Varlık detayı, uzun metin ve grafik hatası': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _open(Routes.instrument(8)),
    text: 'Pasif',
    overrides: () => _marketOverrides(
      instruments: _longInstruments(active: false),
      pricesError: _offline,
    ),
  ),
  'Varlık detayı, geçmiş yok': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _openDetail,
    text: 'Henüz fiyat geçmişi yok',
    overrides: () => _marketOverrides(prices: const []),
  ),
  'Emir ver': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _open(Routes.order(1, OrderSide.sell)),
    text: 'Tümünü sat',
  ),
  _longOrder: _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.order(1, OrderSide.buy))(tester);
      await _tap(tester, find.text('Kişisel portföy'));
      await _tap(tester, find.widgetWithText(MenuItemButton, _longLeague.name));
      await tester.enterText(find.byType(TextField), '999999999');
      await _tap(tester, find.text('Emri kuyruğa gönder'));
    },
    text: "Emirlerim'de gör",
    overrides: _longTradingOverrides,
  ),
  'Emir sonucu': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _open(
      Routes.orderResult,
      extra: OrderOutcome(
        order: order(1, status: OrderStatus.pending),
        portfolioName: _longLeague.name,
      ),
    ),
    text: 'Emrin kuyruğa alındı',
  ),
  'Emirlerim': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _open(Routes.orders),
    text: 'Bu portföyde henüz emir yok',
  ),
  'Emirlerim, uzun metin': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.orders)(tester);
      await _tap(tester, find.text('Kişisel portföy'));
      await _tap(tester, find.widgetWithText(MenuItemButton, _longLeague.name));
    },
    text: 'Bloke 99.999.999,99 ₺',
    overrides: _longTradingOverrides,
  ),
  'İşlemler, uzun metin': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _open(Routes.trades),
    text: 'Komisyon 99.999.999,99 ₺',
    overrides: _longTradingOverrides,
  ),
  'Portföy': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _openPortfolio,
    text: 'İşlem geçmişi',
  ),
  'Portföy, uzun metin': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: (tester) async {
      await _openPortfolio(tester);
      await _tap(tester, find.text('Kişisel portföy'));
      await _tap(tester, find.widgetWithText(MenuItemButton, _longLeague.name));
    },
    text: 'Zarar −99.999.999,99 ₺',
    overrides: _longTradingOverrides,
  ),
  'Ligler': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _go(Routes.leagues),
    text: 'Başlangıç 99.999.999,99 ₺, 2 üye',
    overrides: _leagueOverrides,
  ),
  'Ligler, boş': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _go(Routes.leagues),
    text: 'Henüz bir lige üye değilsin',
  ),
  _joinError: _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.joinLeague)(tester);
      await tester.enterText(find.byType(TextField), 'KMP7X4QA');
      await _tap(tester, find.text('Lige katıl'));
    },
    text: _error.message,
    overrides: () => _leagueOverrides(
      writeError: ApiException(status: 404, message: _error.message),
    ),
  ),
  _leagueForm: _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.newLeague)(tester);
      await _tap(tester, find.widgetWithText(FilledButton, 'Lig oluştur'));
    },
    text: 'Başlangıç bakiyesi 1.000 ile 10.000.000 arasında olmalı',
  ),
  'Ligi düzenle': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _open(Routes.editLeague(campusId)),
    text: 'Değiştirilemez',
    overrides: _leagueOverrides,
  ),
  'Lig detayı, bilgi': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _go(Routes.league(campusId)),
    text: 'Portföyüm',
    overrides: _leagueOverrides,
  ),
  'Lig detayı, süren': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _go(Routes.league(campusId)),
    text: 'Devam ediyor',
    overrides: () => _leagueOverrides(status: 'ACTIVE'),
  ),
  'Lig detayı, biten': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _go(Routes.league(campusId)),
    text: 'Sıralama bitiş anındaki değerlerle sabitlendi.',
    overrides: () => _leagueOverrides(status: 'FINISHED'),
  ),
  'Takip ettiklerim': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _open(Routes.watchlists),
    text: '95.000,1234',
    overrides: _watchlistOverrides,
  ),
  'Takip ettiklerim, boş': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _open(Routes.watchlists),
    text: 'Henüz listen yok',
  ),
  'Listeden çıkarma mesajı': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.watchlists)(tester);
      await _tap(tester, find.byTooltip('USDTRY seçenekleri'));
      await _tap(tester, find.text('Listeden çıkar'));
    },
    text: 'Geri al',
    overrides: _watchlistOverrides,
  ),
  _nameDialog: _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.watchlists)(tester);
      await _tap(tester, find.text('Yeni liste'));
      await tester.enterText(find.byType(TextField), _longListName);
      await _tap(tester, find.text('Listeyi oluştur'));
    },
    text: 'Bu adla bir listeniz var',
    overrides: _watchlistOverrides,
  ),
  'Takip listesine ekle': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.addToWatchlist(1))(tester);
      await _tap(tester, find.text('$_longListName listesine ekle'));
    },
    text: _error.message,
    overrides: () => _watchlistOverrides(
      writeError: ApiException(status: 409, message: _error.message),
    ),
  ),
  'Fiyat alarmları': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _open(Routes.alerts),
    text: '9.999.999.999,9999 ₺',
    overrides: _watchlistOverrides,
  ),
  _alertForm: _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.newAlert(1))(tester);
      await tester.enterText(find.byType(TextField), '9999999999,9999');
      await _tap(tester, find.widgetWithText(FilledButton, 'Alarm kur'));
    },
    text: _error.message,
    overrides: () => _watchlistOverrides(
      writeError: ApiException(status: 422, message: _error.message),
    ),
  ),
  _notifications: _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _open(Routes.notifications),
    text: 'Tümünü okundu yap',
    notifications: _manyNotifications,
  ),
  'Bildirimler, hepsi okunmuş': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _open(Routes.notifications),
    text: 'Hepsini okudun',
    notifications: () => FakeNotificationRepository(
      notifications: [notification(1, isRead: true)],
    ),
  ),
  'Bildirimler, satır siliniyor': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _swipeNotification,
    text: 'Siliniyor',
    notifications: _manyNotifications,
  ),
  'Okunmuşları sil onayı': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.notifications)(tester);
      await tester.tap(find.text('Okunmuşları sil'));
      await tester.pumpAndSettle();
    },
    text: 'Okunmuş bildirimler silinsin mi?',
    notifications: _manyNotifications,
  ),
  'Bildirimler, boş': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _open(Routes.notifications),
    text: 'Bildirimin yok',
  ),
  _users: _Case(
    repository: () => FakeAuthRepository(user: admin),
    signedIn: true,
    steps: _open(Routes.users),
    text: 'Kullanıcı ekle',
    overrides: _userOverrides,
  ),
  'Kullanıcılar, boş': _Case(
    repository: () => FakeAuthRepository(user: admin),
    signedIn: true,
    steps: _open(Routes.users),
    text: 'Aramana uyan kullanıcı yok',
  ),
  'Kullanıcı detayı': _Case(
    repository: () => FakeAuthRepository(user: admin),
    signedIn: true,
    steps: _open(Routes.user(28)),
    text: 'Kullanıcıyı sil',
    overrides: _userOverrides,
  ),
  'Kullanıcı detayı, işlem sürüyor': _Case(
    repository: () => FakeAuthRepository(user: admin),
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.user(29))(tester);
      await _tap(tester, find.text('Aktifleştir'));
    },
    text: 'Aktifleştiriliyor',
    overrides: () => _userOverrides(writeGate: Completer()),
  ),
  'Kullanıcı detayı, kendi hesabı': _Case(
    repository: () => FakeAuthRepository(user: admin),
    signedIn: true,
    steps: _open(Routes.user(admin.id)),
    text: "Bu senin hesabın. Adını ve şifreni Profil'den değiştirirsin.",
    overrides: _userOverrides,
  ),
  'Rol diyaloğu': _Case(
    repository: () => FakeAuthRepository(user: admin),
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.user(30))(tester);
      await _tap(tester, find.text('Rolü değiştir'));
      await _tap(tester, find.text('Admin'));
    },
    text: 'Her şeyi yönetir, emir vermez',
    overrides: _userOverrides,
  ),
  'Pasifleştirme onayı': _Case(
    repository: () => FakeAuthRepository(user: admin),
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.user(30))(tester);
      await _tap(tester, find.text('Pasifleştir'));
    },
    text: '$_longDisplayName pasifleştirilsin mi?',
    overrides: _userOverrides,
  ),
  _userForm: _Case(
    repository: () => FakeAuthRepository(user: admin),
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.newUser)(tester);
      await _tap(tester, find.widgetWithText(FilledButton, 'Kullanıcıyı ekle'));
    },
    text: 'Görünen ad boş olamaz',
    overrides: _userOverrides,
  ),
  'Kullanıcı ekle, kutudaki hata': _Case(
    repository: () => FakeAuthRepository(user: admin),
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.newUser)(tester);
      for (final (index, text) in [
        _longDisplayName,
        'onur@example.com',
        'ornek-sifre',
      ].indexed) {
        await tester.enterText(find.byType(TextFormField).at(index), text);
      }
      // Alan, yazdıktan sonraki karede kendini görünür yere kaydırır.
      await tester.pumpAndSettle();
      await _tap(tester, find.widgetWithText(FilledButton, 'Kullanıcıyı ekle'));
    },
    text: _error.writeMessage,
    overrides: () => _userOverrides(writeError: _error),
  ),
  _adminRole: _Case(
    repository: () => FakeAuthRepository(user: admin),
    signedIn: true,
    steps: _open(Routes.roles),
    text: 'Admin bu yetkiyi kaybedemez',
    overrides: () => FakeBackend().overrides,
  ),
  // En az yetkili rol: dört grup kapalı, "Kaydet" bir değişiklikle açık.
  'Roller, İzleyici': _Case(
    repository: () => FakeAuthRepository(user: admin),
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.roles)(tester);
      await _tap(tester, find.text('İzleyici'));
      await _tap(tester, find.text('LEAGUE_JOIN'));
    },
    text: '2 / 3',
    overrides: () => FakeBackend().overrides,
  ),
  _managedInstruments: _Case(
    repository: () => FakeAuthRepository(user: marketManager),
    signedIn: true,
    steps: _open(Routes.marketManagement),
    text: 'Varlık ekle',
    overrides: _managementOverrides,
  ),
  'Silinemeyen varlık diyaloğu': _Case(
    repository: () => FakeAuthRepository(user: marketManager),
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.marketManagement)(tester);
      await _tap(tester, find.byType(RowMenu).first);
      await _tap(tester, find.text('Sil'));
      await _tap(tester, find.text('Varlığı sil'));
    },
    text: 'Varlık silinemedi',
    overrides: () => _managementOverrides(writeError: instrumentInUse),
  ),
  _newInstrument: _Case(
    repository: () => FakeAuthRepository(user: marketManager),
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.newInstrument)(tester);
      await _tap(tester, find.widgetWithText(FilledButton, 'Varlığı ekle'));
    },
    text: 'Varlık adı boş olamaz',
    overrides: _managementOverrides,
  ),
  _editInstrument: _Case(
    repository: () => FakeAuthRepository(user: marketManager),
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.editInstrument, extra: _longManaged.first)(tester);
      await _tap(tester, find.widgetWithText(FilledButton, 'Kaydet'));
    },
    text: _error.writeMessage,
    overrides: () => _managementOverrides(writeError: _error),
  ),
  _marketEvent: _Case(
    repository: () => FakeAuthRepository(user: marketManager),
    signedIn: true,
    steps: (tester) async {
      await _openManagementTab('Piyasa olayı')(tester);
      await _tap(tester, find.widgetWithText(FilledButton, 'Uygula'));
      // Yatayda sayfa kaymıştır, kesik kalan buton küçük ölçülürdü.
      await tester.ensureVisible(
        find.ancestor(
          of: find.text('Durdur'),
          matching: find.bySubtype<ButtonStyleButton>(),
        ),
      );
    },
    text: 'Yüzde yaz',
    overrides: _managementOverrides,
  ),
  'Piyasa olayı, okunamayan durum ve hedefler': _Case(
    repository: () => FakeAuthRepository(user: marketManager),
    signedIn: true,
    steps: _openManagementTab('Piyasa olayı'),
    text: 'Piyasa olayı uygula',
    overrides: () => _managementOverrides(readError: _error),
  ),
  'Piyasa olayı onayı': _Case(
    repository: () => FakeAuthRepository(user: marketManager),
    signedIn: true,
    steps: (tester) async {
      await _openManagementTab('Piyasa olayı')(tester);
      await _tap(tester, find.text('Sektör'));
      await _tap(tester, find.text('Seç'));
      await _tap(tester, find.text(_longSector));
      await _enter(tester, 0, '12,75');
      await _tap(tester, find.widgetWithText(FilledButton, 'Uygula'));
    },
    text: 'Olay uygulansın mı?',
    overrides: _managementOverrides,
  ),
  'Piyasa yönetimi, duyurular': _Case(
    repository: () => FakeAuthRepository(user: marketManager),
    signedIn: true,
    steps: _openManagementTab('Duyurular'),
    text: 'Yeni duyuru',
    overrides: _managementOverrides,
  ),
  _newAnnouncement: _Case(
    repository: () => FakeAuthRepository(user: marketManager),
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.newAnnouncement)(tester);
      await _tap(tester, find.widgetWithText(FilledButton, 'Duyuruyu yayınla'));
    },
    text: 'Metin boş olamaz',
    overrides: _managementOverrides,
  ),
  _editAnnouncement: _Case(
    repository: () => FakeAuthRepository(user: marketManager),
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.editAnnouncement, extra: _longAnnouncement)(tester);
      await _tap(tester, find.widgetWithText(FilledButton, 'Kaydet'));
    },
    text: _error.writeMessage,
    overrides: () => _managementOverrides(writeError: _error),
  ),
  // En dolu üst bant: iki kısayol, zil ve en geniş rozet.
  'Piyasalar, 99+ rozet': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _openMarkets,
    text: '99+',
    notifications: _manyNotifications,
  ),
  'Portföy, 99+ rozet': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _openPortfolio,
    text: '99+',
    notifications: _manyNotifications,
  ),
  'Menü, 99+ rozet': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _openMenu,
    text: '99+',
    notifications: _manyNotifications,
  ),
};

/// Yazıların kontrastını hazır denetimle ölçer. Sekmelerin, menü öğesinin ve
/// "Hepsini okudun"un yazısı incedir ve denetim kenarını yazı rengi sanabilir,
/// onların rengi kendi testinde hesaplanır. Başka bir yazı yetersizse test düşer.
Future<void> _expectReadable(WidgetTester tester) async {
  final reason = (await textContrastGuideline.evaluate(tester)).reason ?? '';
  final measuredElsewhere = RegExp(
    'label: "(Liglerim|Tüm ligler|Sıralama|Bilgi|'
    'Favoriler|Liste \\d+|$_longListName|'
    'Fiyat üstüne çıkınca|Fiyat altına inince|Fiyat alarmları|Profil|Hepsini okudun)"',
  );
  expect(
    'Expected contrast ratio'.allMatches(reason),
    hasLength(measuredElsewhere.allMatches(reason).length),
    reason: reason,
  );
}

double _contrast(Color a, Color b) {
  final lighter = max(a.computeLuminance(), b.computeLuminance());
  final darker = min(a.computeLuminance(), b.computeLuminance());
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  // Ekran dışında kalan öğeye dokunan adım testi düşürür, uyarıyla geçmez.
  setUpAll(() => WidgetController.hitTestWarningShouldBeFatal = true);
  tearDownAll(() => WidgetController.hitTestWarningShouldBeFatal = false);

  test('NFR-MOB-11 petrol zemindeki ikincil yazı iki temada okunur', () {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      final colors = theme.extension<AppColors>()!;
      expect(
        _contrast(colors.onBandSoft, colors.band),
        greaterThanOrEqualTo(4.5),
      );
    }
  });

  Future<void> open(
    WidgetTester tester,
    _Case screen, {
    Size size = normalPhone,
    double textScale = 1,
    bool dark = false,
  }) async {
    await pumpSession(
      tester,
      screen.repository(),
      savedToken: screen.signedIn ? 'token-1' : null,
      size: size,
      textScale: textScale,
      settings: FakeSettingsStorage(themeMode: dark ? 'dark' : 'light'),
      notifications: screen.notifications?.call(),
      overrides: screen.overrides(),
    );
    await screen.steps?.call(tester);
    await tester.pumpAndSettle();
    expect(find.text(screen.text), findsOneWidget);
  }

  testWidgets('NFR-MOB-11 piyasa süzgecinin yazıları iki temada okunur', (
    tester,
  ) async {
    for (final dark in [false, true]) {
      await open(tester, _cases[_longMarkets]!, dark: dark);
      final filter = find.byType(MarketFilter);
      final surface = Theme.of(tester.element(filter)).colorScheme.surface;
      final texts = tester.renderObjectList<RenderParagraph>(
        find.descendant(of: filter, matching: find.byType(RichText)),
      );
      expect(texts, isNotEmpty);
      for (final text in texts) {
        expect(
          _contrast(text.text.style!.color!, surface),
          greaterThanOrEqualTo(4.5),
          reason: '${text.text.toPlainText()}, koyu: $dark',
        );
      }
    }
  });

  testWidgets('NFR-MOB-11 menü öğelerinin yazıları iki temada okunur', (
    tester,
  ) async {
    for (final dark in [false, true]) {
      await open(tester, _cases['Menü']!, dark: dark);
      final tiles = find.byType(ListTile);
      final surface = Theme.of(tester.element(tiles.first)).colorScheme.surface;
      final texts = tester.renderObjectList<RenderParagraph>(
        find.descendant(
          of: tiles,
          // Simge de yazı olarak çizilir, sadece metinlere bakılır.
          matching: find.descendant(
            of: find.byType(Text),
            matching: find.byType(RichText),
          ),
        ),
      );
      expect([
        for (final text in texts) text.text.toPlainText(),
      ], contains('Fiyat alarmları'));
      for (final text in texts) {
        expect(
          _contrast(text.text.style!.color!, surface),
          greaterThanOrEqualTo(4.5),
          reason: '${text.text.toPlainText()}, koyu: $dark',
        );
      }
    }
  });

  testWidgets('NFR-MOB-11 sekmelerin yazıları iki temada okunur', (
    tester,
  ) async {
    for (final (name, count) in [
      ('Ligler', 2),
      ('Lig detayı, süren', 2),
      ('Takip ettiklerim', 10),
      (_alertForm, 2),
      (_adminRole, 8),
      (_managedInstruments, 3),
    ]) {
      for (final dark in [false, true]) {
        await open(tester, _cases[name]!, dark: dark);
        final tabs = find.byType(AppTabs);
        final context = tester.element(tabs);
        final background = tester.widget<AppTabs>(tabs).onBand
            ? AppColors.of(context).band
            : Theme.of(context).colorScheme.surface;
        final texts = tester.renderObjectList<RenderParagraph>(
          find.descendant(of: tabs, matching: find.byType(RichText)),
        );
        expect(texts, hasLength(count));
        for (final text in texts) {
          expect(
            _contrast(text.text.style!.color!, background),
            greaterThanOrEqualTo(4.5),
            reason: '${text.text.toPlainText()}, koyu: $dark',
          );
        }
      }
    }
  });

  testWidgets('NFR-MOB-11 sıralama satırının yazıları iki temada okunur', (
    tester,
  ) async {
    // Satır tek cümle okunduğu için hazır denetim içindeki yazıları görmez.
    for (final (name, dark) in [
      ('Lig detayı, süren', false),
      ('Lig detayı, süren', true),
      (_homeInvestor, false),
      (_homeInvestor, true),
    ]) {
      await open(tester, _cases[name]!, dark: dark);
      final colors = AppColors.of(tester.element(find.byType(RankRow).first));
      final surface = Theme.of(tester.element(find.byType(RankRow).first))
          .colorScheme
          .surface;
      for (final row in find.byType(RankRow).evaluate()) {
        final RankRow(:rank, :isMe) = row.widget as RankRow;
        final texts = tester.renderObjectList<RenderParagraph>(
          find.descendant(
            of: find.byWidget(row.widget),
            matching: find.byType(RichText),
          ),
        );
        expect(texts, isNotEmpty);
        for (final text in texts) {
          final content = text.text.toPlainText();
          final background = content == '$rank' && rank <= 3
              ? colors.medalColor(rank)!
              : isMe
              ? colors.accent
              : surface;
          expect(
            _contrast(text.text.style!.color!, background),
            greaterThanOrEqualTo(4.5),
            reason: '$rank. satır, $content, koyu: $dark',
          );
        }
      }
    }
  });

  testWidgets('NFR-MOB-11 rozetin ve bildirim satırının yazıları ve simgeleri '
      'iki temada okunur', (tester) async {
    // Satır tek cümle okunduğu ve rozeti `tooltip` söylediği için hazır denetim
    // bu yazıları görmez.
    for (final dark in [false, true]) {
      await open(tester, _cases[_notifications]!, dark: dark);
      final context = tester.element(find.byType(NotificationRow).first);
      final colors = AppColors.of(context);
      final surface = Theme.of(context).colorScheme.surface;
      expect(
        _contrast(colors.onAccent, colors.accent),
        greaterThanOrEqualTo(4.5),
      );
      final row = find.byType(NotificationRow);
      final texts = tester.widgetList<RichText>(
        find.descendant(of: row, matching: find.byType(RichText)),
      );
      expect(texts, isNotEmpty);
      for (final text in texts) {
        // Simge de yazı olarak çizilir, onun da rengi ölçülür.
        expect(
          _contrast(text.text.style!.color!, surface),
          greaterThanOrEqualTo(4.5),
          reason: '${text.text.toPlainText()}, koyu: $dark',
        );
      }

      await open(tester, _cases['Bildirimler, hepsi okunmuş']!, dark: dark);
      final allRead = tester.widget<Text>(find.text('Hepsini okudun'));
      expect(
        _contrast(allRead.style!.color!, surface),
        greaterThanOrEqualTo(4.5),
        reason: 'Hepsini okudun, koyu: $dark',
      );
    }
  });

  testWidgets('NFR-MOB-01 klavye açıkken formların butonuna ulaşılır', (
    tester,
  ) async {
    for (final (name, button) in [
      ('Giriş hatası', 'Giriş yap'),
      ('Kayıt hatası', 'Kayıt ol'),
      (_longOrder, 'Emri kuyruğa gönder'),
      (_joinError, 'Lige katıl'),
      (_leagueForm, 'Lig oluştur'),
      ('Ligi düzenle', 'Kaydet'),
      (_nameDialog, 'Listeyi oluştur'),
      (_alertForm, 'Alarm kur'),
      (_profile, 'Kaydet'),
      (_passwordForm, 'Şifreyi değiştir'),
      (_userForm, 'Kullanıcıyı ekle'),
      (_newInstrument, 'Varlığı ekle'),
      (_editInstrument, 'Kaydet'),
      (_marketEvent, 'Uygula'),
      (_newAnnouncement, 'Duyuruyu yayınla'),
      (_editAnnouncement, 'Kaydet'),
    ]) {
      await open(tester, _cases[name]!, size: smallPhone, textScale: 1.3);
      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      await tester.pumpAndSettle();
      final submit = find.widgetWithText(FilledButton, button);
      await tester.ensureVisible(submit);
      await tester.pumpAndSettle();
      expect(submit.hitTestable(), findsOneWidget, reason: name);
      expect(tester.getRect(submit).bottom, lessThanOrEqualTo(640 - 280));
      expect(tester.takeException(), isNull, reason: name);
      tester.view.resetViewInsets();
    }
  });

  testWidgets('NFR-MOB-01 klavye açıkken adet alanı görünür ve yazılan kalır', (
    tester,
  ) async {
    // Yatayda klavye daha alçaktır.
    for (final (size, scale, keyboard) in [
      (smallPhone, 1.3, 280.0),
      (normalPhone, 1.0, 280.0),
      (landscapePhone, 1.0, 200.0),
    ]) {
      await open(tester, _cases['Emir ver']!, size: size, textScale: scale);
      final field = find.byType(TextField);
      await tester.ensureVisible(field);
      await tester.enterText(field, '45');
      // Klavye yer kaplayınca alt çubuk içerikle kaymaya başlar.
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await tester.pumpAndSettle();
      expect(field.hitTestable(), findsOneWidget, reason: '$size');
      expect(find.text('45'), findsOneWidget, reason: '$size');
      expect(
        tester.testTextInput.isVisible,
        isTrue,
        reason: 'odak kaybolmaz, $size',
      );
      expect(tester.takeException(), isNull, reason: '$size');
      tester.view.resetViewInsets();
    }
  });

  testWidgets('NFR-MOB-01 klavye açıkken arama kutusu görünür ve taşmaz', (
    tester,
  ) async {
    for (final name in ['Piyasalar', _users]) {
      for (final size in [smallPhone, landscapePhone]) {
        await open(tester, _cases[name]!, size: size);
        await tester.showKeyboard(find.byType(TextField));
        tester.view.viewInsets = const FakeViewPadding(bottom: 280);
        await tester.pumpAndSettle();
        expect(find.byType(TextField).hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull, reason: '$name, $size');
        tester.view.resetViewInsets();
      }
    }
  });

  testWidgets('NFR-MOB-01 ana sayfadaki kendi satırında kelime bölünmez', (
    tester,
  ) async {
    for (final (size, scale) in [
      (smallPhone, 1.0),
      (smallPhone, 1.3),
      (normalPhone, 1.0),
    ]) {
      await open(tester, _cases[_homeInvestor]!, size: size, textScale: scale);
      for (final text in ['100', 'Sen', 'Sıralamayı aç', '99.999.999,99 ₺']) {
        final paragraph = tester.renderObject<RenderParagraph>(
          find
              .descendant(
                of: find.descendant(
                  of: find.byType(RankRow),
                  matching: find.text(text),
                ),
                matching: find.byType(RichText),
              )
              .first,
        );
        expect(
          paragraph.size.height,
          lessThan(
            paragraph.getFullHeightForCaret(const TextPosition(offset: 0)) *
                1.5,
          ),
          reason: '$text tek satırdır, $size x$scale',
        );
      }
    }
  });

  testWidgets('NFR-MOB-01 yönetim kısayolları iki sütundur, büyük yazıda '
      'tek sütuna iner', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final (size, scale, columns) in [
      (smallPhone, 1.0, 2),
      (smallPhone, 1.3, 1),
      (normalPhone, 1.0, 2),
      (landscapePhone, 1.0, 2),
    ]) {
      for (final owned in [
        admin.permissions,
        // Geliştirici modunda görünen, izni olmayan kısayollar.
        const <String>{},
      ]) {
        await pumpApp(
          tester,
          Scaffold(
            body: SingleChildScrollView(
              child: ManagementSection(items: _managementItems, owned: owned),
            ),
          ),
          size: size,
          textScale: scale,
        );
        final first = tester.getTopLeft(find.text('Kullanıcılar'));
        final second = tester.getTopLeft(find.text('Roller ve yetkiler'));
        expect(first.dy == second.dy ? 2 : 1, columns, reason: '$size x$scale');
        expect(tester.takeException(), isNull, reason: '$size x$scale');
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      }
    }
    semantics.dispose();
  });

  testWidgets('NFR-MOB-01 en uzun yetki açıklamasında kutu satırın başında '
      'kalır', (tester) async {
    for (final (size, textScale) in [
      (smallPhone, 1.0),
      (smallPhone, 1.3),
      (normalPhone, 1.0),
      (landscapePhone, 1.0),
    ]) {
      await open(tester, _cases[_adminRole]!, size: size, textScale: textScale);
      final row = find.widgetWithText(
        CheckboxListTile,
        'Piyasa olayı tetikleme, simülatörü durdurma ve başlatma',
      );
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      Rect inRow(Finder finder) =>
          tester.getRect(find.descendant(of: row, matching: finder));
      final text = inRow(find.textContaining('simülatörü'));
      expect(inRow(find.byType(Checkbox)).right, lessThanOrEqualTo(text.left));
      expect(text.right, lessThanOrEqualTo(size.width - 20));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('NFR-MOB-01 geliştirici modunda uzun adlı yönetim sekmeleri ve '
      'etiketli butonlar taşmaz', (tester) async {
    for (final (size, textScale) in [
      (smallPhone, 1.0),
      (smallPhone, 1.3),
      (normalPhone, 1.0),
      (landscapePhone, 1.0),
    ]) {
      await pumpSession(
        tester,
        FakeAuthRepository(user: viewer),
        savedToken: 'token-1',
        size: size,
        textScale: textScale,
        settings: FakeSettingsStorage(developerMode: true),
        overrides: _managementOverrides(),
      );
      await _open(Routes.marketManagement)(tester);
      for (final label in [
        'Piyasa olayı (geliştirici)',
        'Duyurular (geliştirici)',
        'Varlıklar (geliştirici)',
      ]) {
        await _tap(tester, find.text(label));
        expect(tester.takeException(), isNull, reason: '$label, $size');
      }
    }
  });

  testWidgets('NFR-MOB-01 en uzun ad taşmaz', (tester) async {
    final name = _longDisplayName;
    expect(name.length, 50);
    final user = User(
      id: investor.id,
      email: investor.email,
      displayName: name,
      roleCode: investor.roleCode,
      permissions: investor.permissions,
    );
    await pumpSession(
      tester,
      FakeAuthRepository(user: user),
      savedToken: 'token-1',
      size: smallPhone,
      textScale: 1.3,
    );
    await _openMenu(tester);
    expect(find.text('$name · Yatırımcı'), findsOneWidget);
    await _open(Routes.profile)(tester);
    expect(find.text(name), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('NFR-MOB-01 raporda uzun hacim küçülür, uzun sembol kısalır, '
      'çubuğa ve açıklamaya yer kalır', (tester) async {
    for (final (size, scale, isBelow) in [
      (smallPhone, 1.0, true),
      (smallPhone, 1.3, true),
      (normalPhone, 1.0, true),
      (landscapePhone, 1.0, false),
    ]) {
      await open(tester, _cases[_report]!, size: size, textScale: scale);
      final reason = '$size x$scale';
      // Yazı ekranda göründüğü hâliyle sütununa sığar.
      final volume = tester.getRect(
        find.descendant(
          of: find.byType(FittedBox),
          matching: find.text('1.234.567.890,12 ₺'),
        ),
      );
      expect(volume.left, greaterThan(size.width / 2), reason: reason);
      expect(volume.right, lessThanOrEqualTo(size.width - 20), reason: reason);
      // Küçülen sayı satırı uzatmaz, adı da yanındakiyle aynı hizadadır.
      final label = tester.getRect(find.text('Bugünkü hacim'));
      final title = tester.getRect(
        find.text('Bugün en çok işlem gören varlıklar'),
      );
      expect(
        label.bottom,
        tester.getRect(find.text('Bugünkü işlem')).bottom,
        reason: reason,
      );
      expect(title.top - label.bottom, lessThan(36), reason: reason);

      final symbol = tester.getRect(
        find.descendant(
          of: find.byType(TopInstrumentsChart),
          matching: find.text('W' * 20),
        ),
      );
      expect(symbol.left, 20, reason: reason);
      final count = tester.getRect(
        find.descendant(
          of: find.byType(TopInstrumentsChart),
          matching: find.text('9.999.999'),
        ),
      );
      expect(count.right, closeTo(size.width - 20, 1), reason: reason);
      expect(count.left - symbol.right, greaterThan(40), reason: reason);

      // Açıklama yana sığmayınca pastanın altına iner.
      final pie = tester.getRect(find.byType(PieChart));
      final name = tester.getRect(find.text('Borsa İstanbul'));
      expect(pie.size, const Size(132, 132), reason: reason);
      expect(name.top > pie.bottom, isBelow, reason: reason);
      expect(name.left > pie.right, !isBelow, reason: reason);
    }
  });

  for (final MapEntry(key: name, value: screen) in _cases.entries) {
    testWidgets('NFR-MOB-01 $name küçük, büyük yazılı ve yatay ekrana sığar', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      for (final (size, scale) in [
        (smallPhone, 1.0),
        (smallPhone, 1.3),
        (normalPhone, 1.0),
        (landscapePhone, 1.0),
      ]) {
        await open(tester, screen, size: size, textScale: scale);
        expect(tester.takeException(), isNull, reason: '$size x$scale');
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      }
      semantics.dispose();
    });

    testWidgets('NFR-MOB-01 $name tablet genişliğine sığar', (tester) async {
      for (final scale in [1.0, 1.3]) {
        await open(tester, screen, size: tablet, textScale: scale);
        expect(tester.takeException(), isNull, reason: 'x$scale');
      }
    });

    // Hazır denetim ince yazıda harfin yumuşatılmış kenarını yazı rengi
    // sanabiliyor. Bu iki ekranın yazı rengi doğrudan hesaplanır.
    if (name == _longWait || name == _longMarkets) continue;

    for (final dark in [false, true]) {
      final theme = dark ? 'koyu' : 'açık';
      testWidgets('NFR-MOB-11 $name $theme temada okunur ve dokunulur', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await open(tester, screen, dark: dark);
        await _expectReadable(tester);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        semantics.dispose();
      });
    }
  }
}
