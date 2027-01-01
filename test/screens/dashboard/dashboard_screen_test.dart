// P04 – Ana sayfa testleri, P10 – bölümler, P11 – gerçek Kullanıcılar öğesi,
// P12 – gerçek Roller öğesi, P13 – gerçek Piyasa yönetimi öğesi, P14 –
// gerçek Raporlar öğesi ve "Raporlara git", P15 – invariant'lar
import 'dart:async';

import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/models/league.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/models/watchlist.dart';
import 'package:borsalig_mobile/providers/home_providers.dart';
import 'package:borsalig_mobile/providers/portfolio_providers.dart';
import 'package:borsalig_mobile/screens/announcements/announcement_screen.dart';
import 'package:borsalig_mobile/screens/announcements/announcements_screen.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/screens/dashboard/markets_section.dart';
import 'package:borsalig_mobile/screens/dashboard/home_section.dart';
import 'package:borsalig_mobile/screens/leagues/league_detail_screen.dart';
import 'package:borsalig_mobile/screens/leagues/leagues_screen.dart';
import 'package:borsalig_mobile/screens/markets/instrument_detail_screen.dart';
import 'package:borsalig_mobile/screens/markets/markets_screen.dart';
import 'package:borsalig_mobile/screens/menu/menu_items.dart';
import 'package:borsalig_mobile/screens/reports/reports_screen.dart';
import 'package:borsalig_mobile/screens/portfolio/portfolio_screen.dart';
import 'package:borsalig_mobile/screens/watchlist/watchlists_screen.dart';
import 'package:borsalig_mobile/widgets/announcement_row.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/instrument_row.dart';
import 'package:borsalig_mobile/widgets/portfolio_picker.dart';
import 'package:borsalig_mobile/widgets/rank_row.dart';
import 'package:borsalig_mobile/widgets/refresh_bar.dart';
import 'package:borsalig_mobile/widgets/skeleton_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/fake_announcement_repository.dart';
import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/fake_settings_storage.dart';
import '../../support/fake_watchlist_repository.dart';
import '../../support/pump_session.dart';
import '../../support/test_league_data.dart';
import '../../support/test_portfolio_data.dart';
import '../../support/test_users.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');
const _unreadable = 'Bu bölüm okunamadı';

User _userWith(Set<String> codes) => User(
  id: investor.id,
  email: investor.email,
  displayName: investor.displayName,
  roleCode: 'DENEME',
  permissions: codes,
);

League _active(int id, {String? name, DateTime? leftAt}) =>
    league(id, name: name ?? 'Lig $id', status: 'ACTIVE', leftAt: leftAt);

void main() {
  late FakeBackend backend;
  late FakeAuthRepository auth;
  late ProviderContainer container;

  setUp(() {
    backend = FakeBackend();
    auth = FakeAuthRepository();
  });

  Future<void> open(
    WidgetTester tester, {
    User user = investor,
    List<MenuItem>? menu,
    bool developerMode = false,
  }) async {
    auth.user = user;
    container = await pumpSession(
      tester,
      auth,
      savedToken: 'token-1',
      settings: FakeSettingsStorage(developerMode: developerMode),
      // Menü verilirse kısayollar onunla ve örnek sayfayla denenir.
      routes: menu == null
          ? null
          : [
              GoRoute(path: '/', builder: (_, _) => const SizedBox()),
              GoRoute(path: '/login', builder: (_, _) => const SizedBox()),
              GoRoute(
                path: '/dashboard',
                builder: (_, _) => DashboardScreen(menu: menu),
              ),
              GoRoute(
                path: '/users',
                builder: (_, _) => const Text('Kullanıcı sayfası'),
              ),
            ],
      overrides: backend.overrides,
    );
  }

  /// Görünen bölüm başlıkları, yukarıdan aşağı.
  List<String> titles(WidgetTester tester) => [
    for (final header in tester.widgetList<HomeSectionHeader>(
      find.byType(HomeSectionHeader),
    ))
      header.title,
  ];

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> pullDown(WidgetTester tester) async {
    await tester.fling(
      find.byType(SingleChildScrollView).first,
      const Offset(0, 300),
      1000,
    );
    await tester.pumpAndSettle();
  }

  AppTopBar topBar(WidgetTester tester) =>
      tester.widget(find.byType(AppTopBar));

  group('Roller', () {
    testWidgets('FR-MOB-09 Yatırımcının bölümleri', (tester) async {
      backend.leagues.leagues = [_active(2), _active(1)];
      await open(tester);
      expect(find.byType(RankRow), findsOneWidget);
      expect(titles(tester), [
        'Kişisel portföy',
        'Takip ettiklerim',
        'Diğer ligin',
        'Piyasalar',
        'Duyurular',
      ]);
      expect(backend.reports.requests, 0);
      expect(find.byTooltip('Fiyat alarmları'), findsOneWidget);
    });

    testWidgets('FR-MOB-09 İzleyicinin bölümleri', (tester) async {
      backend.leagues.leagues = manyLeagues(4);
      await open(tester, user: viewer);
      expect(titles(tester), ['Son ligler', 'Piyasalar', 'Duyurular']);
      expect(topBar(tester).title, 'Ana sayfa');
      expect(backend.reports.requests, 0);
      expect(backend.portfolios.listRequests, 0);
      expect(backend.watchlists.listRequests, 0);
      expect(backend.leagues.rankingRequests, isEmpty);
      expect(find.byTooltip('Fiyat alarmları'), findsNothing);
    });

    for (final (user, shortcuts) in [
      (marketManager, ['Piyasa yönetimi', 'Raporlar']),
      (
        admin,
        ['Kullanıcılar', 'Roller ve yetkiler', 'Piyasa yönetimi', 'Raporlar'],
      ),
    ]) {
      testWidgets('FR-MOB-09 ${user.roleCode} bölümleri ve '
          'kısayolları', (tester) async {
        await open(tester, user: user, menu: menuItems);
        expect(topBar(tester).title, 'Bugün');
        expect(titles(tester), ['Piyasalar', 'Son ligler', 'Duyurular']);
        final labels = [
          for (final item in menuItems)
            if (find.text(item.label).evaluate().isNotEmpty) item.label,
        ];
        expect(labels, shortcuts);
        // Sıra: Bugün, Piyasalar, kısayollar, son ligler.
        double y(String text) => tester.getTopLeft(find.text(text)).dy;
        expect(y('işlem'), lessThan(y('Piyasalar')));
        expect(y('Piyasalar'), lessThan(y('Raporlar')));
        expect(y('Raporlar'), lessThan(y('Son ligler')));
        expect(backend.portfolios.listRequests, 0);
        expect(backend.watchlists.listRequests, 0);
      });
    }

    testWidgets('FR-MOB-09 kısayol kendi sayfasını açar', (tester) async {
      await open(tester, user: admin, menu: menuItems);
      await tap(tester, find.text('Kullanıcılar'));
      expect(find.text('Kullanıcı sayfası'), findsOneWidget);
    });

    testWidgets('FR-MOB-09 menüde yönetim öğesi yokken kısayol '
        'yoktur', (tester) async {
      await open(
        tester,
        user: admin,
        menu: [
          for (final item in menuItems)
            if (item.section != MenuSection.management) item,
        ],
      );
      expect(titles(tester), ['Piyasalar', 'Son ligler', 'Duyurular']);
      expect(find.text('Kullanıcılar'), findsNothing);
    });

    testWidgets('FR-MOB-13 geliştirici modu kısayolları işaretiyle açar, '
        'bölümleri açmaz', (tester) async {
      await open(tester, user: viewer, menu: menuItems, developerMode: true);
      expect(find.text('Kullanıcılar'), findsOneWidget);
      // Dört kısayol, üst banttaki alarm simgesi ve "Yeni duyuru".
      expect(find.text('geliştirici'), findsNWidgets(6));
      expect(titles(tester), ['Piyasalar', 'Son ligler', 'Duyurular']);
      expect(backend.reports.requests, 0);
      expect(backend.portfolios.listRequests, 0);
      expect(backend.watchlists.listRequests, 0);
      expect(backend.leagues.listRequests.single.scope, 'all');
    });

    testWidgets('FR-MOB-06 yetki kalkınca bölüm kaybolur, isteği durur', (
      tester,
    ) async {
      backend.leagues.leagues = [_active(1)];
      await open(tester);
      auth.user = viewer;
      await refreshPermissions(tester, container);
      expect(titles(tester), ['Son ligler', 'Piyasalar', 'Duyurular']);
      final before = (
        backend.portfolios.listRequests,
        backend.portfolios.detailRequests.length,
        backend.watchlists.listRequests,
        backend.leagues.rankingRequests.length,
      );
      await tester.pump(const Duration(minutes: 2));
      expect((
        backend.portfolios.listRequests,
        backend.portfolios.detailRequests.length,
        backend.watchlists.listRequests,
        backend.leagues.rankingRequests.length,
      ), before);
    });
  });

  group('Lig', () {
    testWidgets('FR-LGE-12 başlık, kendi satırı ve iki komşu', (tester) async {
      backend.leagues
        ..leagues = [_active(1, name: 'Kampüs Ligi')]
        ..ranking = ranking;
      await open(tester);
      expect(topBar(tester).title, 'Kampüs Ligi');
      expect(topBar(tester).subtitle, 'Bitiş 29.01.2027, 3 üye');
      final row = find.byType(RankRow);
      for (final text in ['3', 'Sen', 'Sıralamayı aç', '+4.285,40 ₺']) {
        expect(
          find.descendant(of: row, matching: find.text(text)),
          findsOneWidget,
          reason: text,
        );
      }
      expect(tester.getSize(row).height, greaterThanOrEqualTo(76));
      // Komşular: sıra, ad, toplam. Kâr/zararları ve birinci yazılmaz.
      expect(find.text('Mert Yıldız'), findsOneWidget);
      expect(find.text('108.020,00 ₺'), findsOneWidget);
      expect(find.text('Deniz Ak'), findsOneWidget);
      expect(find.text('+8.020,00 ₺'), findsNothing);
      expect(find.text('Zeynep Arslan'), findsNothing);
      // Tek ligi olan kullanıcıda "Diğer ligin" bölümü yoktur.
      expect(titles(tester), isNot(contains(startsWith('Diğer'))));

      await tap(tester, row);
      expect(find.byType(LeagueDetailScreen), findsOneWidget);
    });

    for (final (name, ranks, above, below) in [
      ('birincinin üstünde', [1, 2], false, true),
      ('sonuncunun altında', [2, 1], true, false),
      ('tek üyenin', [1], false, false),
    ]) {
      testWidgets('FR-LGE-12 $name komşusu yoktur', (tester) async {
        final me = rank(ranks.first, userId: investor.id);
        backend.leagues
          ..leagues = [_active(1)]
          ..ranking = [if (above) rank(1), me, if (below) rank(2)];
        await open(tester);
        expect(find.byType(RankRow), findsOneWidget);
        expect(find.text('1. oyuncu'), above ? findsOneWidget : findsNothing);
        expect(find.text('2. oyuncu'), below ? findsOneWidget : findsNothing);
      });
    }

    testWidgets('INV-05 sıralama backend\'in sırasıyla çizilir, yeniden '
        'dizilmez', (tester) async {
      // Ne sıra numarası ne de toplam varlık sıralı gelir.
      backend.leagues
        ..leagues = [_active(1)]
        ..ranking = [
          rank(4, totalValue: 90000),
          rank(2, totalValue: 70000),
          rank(5, userId: investor.id, totalValue: 80000),
          rank(1, totalValue: 60000),
          rank(3, totalValue: 110000),
        ];
      await open(tester);
      double y(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(y('2. oyuncu'), lessThan(y('Sen')));
      expect(y('Sen'), lessThan(y('1. oyuncu')));
      expect(tester.widget<RankRow>(find.byType(RankRow)).rank, 5);
      for (final text in ['70.000,00 ₺', '80.000,00 ₺', '60.000,00 ₺']) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(find.text('3. oyuncu'), findsNothing);
      expect(find.text('4. oyuncu'), findsNothing);
    });

    testWidgets('FR-LGE-12 dört devam eden ligde üç sıralama istenir', (
      tester,
    ) async {
      backend.leagues.leagues = [for (var id = 4; id > 0; id--) _active(id)];
      backend.leagues.rankings[3] = [
        for (var i = 1; i < 5; i++) rank(i),
        rank(5, userId: investor.id),
      ];
      await open(tester);
      expect(backend.leagues.rankingRequests, [4, 3, 2]);
      expect(topBar(tester).title, 'Lig 4');
      expect(titles(tester), contains('Diğer liglerin'));
      expect(find.text('3 kişide 5. sıradasın'), findsOneWidget);
      expect(find.text('Lig 1'), findsNothing);
      await tap(tester, find.text('Lig 3'));
      expect(
        tester.widget<LeagueDetailScreen>(find.byType(LeagueDetailScreen)).id,
        3,
      );
    });

    testWidgets('FR-LGE-12 sıralamasında kendi satırı olmayan lig atlanır', (
      tester,
    ) async {
      backend.leagues.leagues = [_active(2), _active(1)];
      backend.leagues.rankings[2] = [rank(1)];
      await open(tester);
      expect(topBar(tester).title, 'Lig 1');
      expect(find.text('Lig 2'), findsNothing);
    });

    testWidgets('FR-LGE-10 devam eden lig yoksa bunu söyler', (tester) async {
      backend.leagues.leagues = [
        league(3, status: 'FINISHED'),
        league(2, status: 'PENDING'),
        _active(1, leftAt: DateTime(2027, 1, 5)),
      ];
      await open(tester);
      expect(topBar(tester).title, 'Ana sayfa');
      expect(topBar(tester).subtitle, isNull);
      expect(find.byType(RankRow), findsNothing);
      expect(titles(tester), contains('Liglerin'));
      expect(find.text('Devam eden ligin yok.'), findsOneWidget);
      await tap(tester, find.text('Liglere git'));
      expect(find.byType(LeaguesScreen), findsOneWidget);
    });

    testWidgets('FR-LGE-10 İzleyici en yeni üç ligi görür', (tester) async {
      backend.leagues.leagues = manyLeagues(5);
      await open(tester, user: viewer);
      expect(find.text('Lig 5'), findsOneWidget);
      expect(find.text('Lig 3'), findsOneWidget);
      expect(find.text('Lig 2'), findsNothing);
      await tap(tester, find.text('Lig 4'));
      expect(find.byType(LeagueDetailScreen), findsOneWidget);
    });

    testWidgets('FR-LGE-10 hiç lig yoksa İzleyiciye söylenir', (tester) async {
      await open(tester, user: viewer);
      expect(find.text('Henüz lig yok'), findsOneWidget);
    });
  });

  group('Portföy', () {
    testWidgets('FR-PRT-03 kişisel portföyün değerleri geldiği gibi yazılır', (
      tester,
    ) async {
      backend.portfolios
        ..portfolios = [campusLeague, personal]
        ..details = {
          personal.id: portfolio(
            personal.id,
            totalValue: 90000,
            profitLoss: -1234.5,
            availableCash: 777.25,
          ),
        };
      await open(tester);
      expect(find.text('90.000,00 ₺'), findsOneWidget);
      expect(find.text('Zarar −1.234,50 ₺'), findsOneWidget);
      expect(find.text('777,25 ₺'), findsOneWidget);
      expect(backend.portfolios.detailRequests, [personal.id]);
    });

    testWidgets('INV-01 eksi nakit gizlenmez', (tester) async {
      backend.portfolios.details = {
        personal.id: portfolio(
          personal.id,
          cashBalance: -50,
          reservedCash: 0,
          availableCash: -50,
        ),
      };
      await open(tester);
      expect(find.text('−50,00 ₺'), findsOneWidget);
    });

    testWidgets('INV-03 nakit ve hisselerle uyuşmayan toplam olduğu gibi '
        'yazılır', (tester) async {
      backend.portfolios.details = {
        personal.id: portfolio(
          personal.id,
          cashBalance: 10,
          reservedCash: 0,
          availableCash: 10,
          holdingsValue: 20,
          totalValue: 55555.55,
          startingBalance: 100,
          profitLoss: 7,
        ),
      };
      await open(tester);
      expect(find.text('55.555,55 ₺'), findsOneWidget);
      expect(find.text('Kâr +7,00 ₺'), findsOneWidget);
      expect(find.text('10,00 ₺'), findsOneWidget);
    });

    testWidgets('FR-PRT-02 "Portföye git" seçili lig portföyünü bırakıp '
        'kişiseli açar', (tester) async {
      backend.portfolios.portfolios = [personal, campusLeague];
      await open(tester);
      container
          .read(selectedPortfolioIdProvider.notifier)
          .select(campusLeague.id);
      await tap(tester, find.text('Portföye git'));
      expect(find.byType(PortfolioScreen), findsOneWidget);
      expect(
        tester.widget<PortfolioPicker>(find.byType(PortfolioPicker)).selectedId,
        personal.id,
      );
    });

    testWidgets('FR-PRT-08 portföy yetkisi olmayanda bölüm ve istek yok', (
      tester,
    ) async {
      await open(
        tester,
        user: _userWith(
          {...investor.permissions}..remove(Permissions.portfolioRead),
        ),
      );
      expect(titles(tester), isNot(contains('Kişisel portföy')));
      expect(titles(tester), contains('Takip ettiklerim'));
      expect(backend.portfolios.listRequests, 0);
    });

    testWidgets('FR-PRT-02 kişisel portföyü olmayanda bölüm yoktur', (
      tester,
    ) async {
      backend.portfolios.portfolios = [];
      await open(tester);
      expect(backend.portfolios.listRequests, 1);
      expect(find.text('Kişisel portföy'), findsNothing);
      expect(find.text('Takip ettiklerim'), findsOneWidget);
    });

    testWidgets('FR-PRT-02 portföy listesi okunamazsa bölüm söyler', (
      tester,
    ) async {
      backend.portfolios.error = _offline;
      await open(tester);
      expect(find.text(_unreadable), findsOneWidget);
      backend.portfolios.error = null;
      await tap(tester, find.text('Tekrar dene'));
      expect(find.text('100.976,02 ₺'), findsOneWidget);
    });
  });

  group('Takip', () {
    testWidgets('FR-WCH-02 ilk listenin ilk dört varlığı', (tester) async {
      backend.watchlists.lists = [
        watchlist(5, 'Favoriler', [
          'AAPL',
          'AKBNK',
          'BTC',
          'PGSUS',
          'THYAO',
          'USDTRY',
        ]),
        watchlist(6, 'Uzun vade', ['THYAO']),
      ];
      await open(tester);
      final rows = tester.widgetList<InstrumentRow>(find.byType(InstrumentRow));
      expect(
        [for (final row in rows) row.symbol],
        ['AAPL', 'AKBNK', 'BTC', 'PGSUS'],
      );
      await tap(tester, find.text('AKBNK'));
      expect(find.byType(InstrumentDetailScreen), findsOneWidget);
    });

    testWidgets('FR-WCH-02 pasif varlık işaretlidir, "Listeyi aç"', (
      tester,
    ) async {
      backend.watchlists.lists = [
        Watchlist(id: 5, name: 'Favoriler', items: [itemOf(1, active: false)]),
      ];
      await open(tester);
      expect(find.text('Pasif'), findsOneWidget);
      await tap(tester, find.text('Listeyi aç'));
      expect(find.byType(WatchlistsScreen), findsOneWidget);
    });

    for (final (name, hasList) in [
      ('liste yoksa', false),
      ('ilk liste boşsa', true),
    ]) {
      testWidgets('FR-WCH-02 $name liste oluşturmaya götürür', (tester) async {
        backend.watchlists.lists = [
          if (hasList) ...[
            watchlist(5, 'Boş'),
            watchlist(6, 'Dolu', ['THYAO']),
          ],
        ];
        await open(tester);
        expect(find.text('Takip listen boş.'), findsOneWidget);
        expect(find.byType(InstrumentRow), findsNothing);
        expect(find.text('Listeyi aç'), findsNothing);
        await tap(tester, find.text('Takip listesi oluştur'));
        expect(find.byType(WatchlistsScreen), findsOneWidget);
      });
    }
  });

  testWidgets('FR-MKT-01 piyasaların saati ve durumu', (tester) async {
    await open(tester);
    expect(find.text('BIST'), findsOneWidget);
    expect(find.text('10:00–18:00'), findsOneWidget);
    expect(find.text('Gün boyu'), findsNWidgets(2));
    expect(find.text('Açık'), findsNWidgets(3));
    final colors = AppColors.light;
    expect(
      tester.widget<Text>(find.text('Açık').first).style!.color,
      colors.profit,
    );
    expect(
      tester.widget<Text>(find.text('Kapalı')).style!.color,
      isNot(colors.profit),
    );
    await tap(tester, find.text('Varlıkları gör'));
    expect(find.byType(MarketsScreen), findsOneWidget);
  });

  group('Bugün', () {
    testWidgets('FR-RPT-01 işlem ve hacim geldiği gibi yazılır', (
      tester,
    ) async {
      await open(tester, user: marketManager);
      expect(find.text('164'), findsOneWidget);
      expect(find.text('777.135,75 ₺'), findsOneWidget);
      expect(find.text('hacim'), findsOneWidget);
      expect(find.text('Bugün'), findsOneWidget, reason: 'sadece üst bantta');
    });

    testWidgets('FR-RPT-01 bölümün tamamı Raporlar\'ı açar, "Raporlara git" '
        'sayıların altındadır', (tester) async {
      await open(tester, user: marketManager);
      Rect rect(String text) => tester.getRect(find.text(text));
      expect(rect('Raporlara git').top, greaterThan(rect('hacim').bottom));
      expect(rect('Raporlara git').left, rect('164').left);
      for (final text in ['Raporlara git', '164', 'hacim']) {
        await tap(tester, find.text(text));
        expect(find.byType(ReportsScreen), findsOneWidget, reason: text);
        await tap(tester, find.byTooltip('Geri'));
        expect(find.byType(ReportsScreen), findsNothing);
      }
      // Yazının sağındaki boşluk da bölümdür.
      await tester.tapAt(Offset(300, rect('Raporlara git').center.dy));
      await tester.pumpAndSettle();
      expect(find.byType(ReportsScreen), findsOneWidget);
    });

    testWidgets('NFR-MOB-11 bölüm ekran okuyucuya tek butondur', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(tester, user: marketManager);
      expect(
        tester.getSemantics(find.text('Raporlara git')),
        isSemantics(
          label: '164\nişlem\n777.135,75 ₺\nhacim\nRaporlara git',
          isButton: true,
          hasTapAction: true,
        ),
      );

      // Sayıların adı da yazıyorsa o da aynı butonun içinde okunur.
      backend.leagues.leagues = [_active(1)];
      await open(
        tester,
        user: _userWith({...investor.permissions, Permissions.reportRead}),
      );
      expect(
        tester.getSemantics(find.text('Raporlara git')),
        isSemantics(
          label: 'Bugün\n164\nişlem\n777.135,75 ₺\nhacim\nRaporlara git',
          isButton: true,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('FR-RPT-01 portföyü de olan rolde sayıların adı yazar', (
      tester,
    ) async {
      backend.leagues.leagues = [_active(1)];
      await open(
        tester,
        user: _userWith({...investor.permissions, Permissions.reportRead}),
      );
      expect(topBar(tester).title, 'Lig 1');
      expect(find.text('Bugün'), findsOneWidget);
      // Yönetici sayfasıdır: Piyasalar üstte.
      expect(titles(tester).first, 'Piyasalar');
    });
  });

  group('Duyurular', () {
    testWidgets('FR-ANN-01 son üç duyuru, yazan, zaman ve "düzenlendi"', (
      tester,
    ) async {
      backend.announcements.announcements = [
        announcement(9, title: 'Bakım', updatedAt: DateTime(2026, 12, 25)),
        ...manyAnnouncements(5),
      ];
      await open(tester);
      expect(find.byType(AnnouncementRow), findsNWidgets(3));
      expect(
        find.text('Barış Güneş, 24.12.2026 09:40, düzenlendi'),
        findsOneWidget,
      );
      expect(find.text('Barış Güneş, 24.12.2026 09:40'), findsNWidgets(2));
      await tap(tester, find.text('Bakım'));
      expect(
        tester
            .widget<AnnouncementScreen>(find.byType(AnnouncementScreen))
            .announcement
            .id,
        9,
      );
    });

    testWidgets('FR-ANN-01 metnin ilk iki satırı görünür, "Tümünü gör"', (
      tester,
    ) async {
      backend.announcements.announcements = [
        announcement(1, body: 'Satır\n' * 8),
      ];
      await open(tester);
      final body = tester.widget<Text>(find.textContaining('Satır\n'));
      expect((body.maxLines, body.overflow), (2, TextOverflow.ellipsis));
      await tap(tester, find.text('Tümünü gör'));
      expect(find.byType(AnnouncementsScreen), findsOneWidget);
    });

    testWidgets('FR-ANN-01 duyuru yoksa söylenir', (tester) async {
      await open(tester);
      expect(find.text('Henüz duyuru yok'), findsOneWidget);
      expect(find.text('Tümünü gör'), findsNothing);
    });
  });

  group('Durumlar', () {
    testWidgets('NFR-MOB-02 her bölüm kendi verisini bekler', (tester) async {
      final gate = backend.watchlists.gate = Completer<void>();
      await open(tester);
      expect(find.byType(SkeletonRow), findsNWidgets(2));
      expect(find.text('100.976,02 ₺'), findsOneWidget);
      expect(find.text('BIST'), findsOneWidget);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(SkeletonRow), findsNothing);
      expect(find.text('Takip listen boş.'), findsOneWidget);
    });

    testWidgets('NFR-MOB-02 lig bölümleri okunana kadar tek yerde bekler', (
      tester,
    ) async {
      backend.leagues.leagues = [_active(2), _active(1)];
      final gate = backend.leagues.gate = Completer<void>();
      await open(tester);
      expect(titles(tester).first, 'Liglerin');
      expect(find.byType(SkeletonRow), findsNWidgets(2));
      expect(topBar(tester).title, 'Ana sayfa');
      gate.complete();
      await tester.pumpAndSettle();
      expect(topBar(tester).title, 'Lig 2');
      expect(titles(tester), isNot(contains('Liglerin')));
    });

    testWidgets('NFR-MOB-02 okunamayan bölüm diğerlerini etkilemez, "Tekrar '
        'dene" sadece onu okur', (tester) async {
      backend.leagues.error = _offline;
      await open(tester);
      expect(find.text(_unreadable), findsOneWidget);
      expect(titles(tester).first, 'Liglerin');
      expect(find.text('100.976,02 ₺'), findsOneWidget);
      expect(find.byType(StaleBar), findsNothing);
      final others = (
        backend.portfolios.listRequests,
        backend.watchlists.listRequests,
        backend.markets.marketRequests,
        backend.announcements.listRequests.length,
      );

      backend.leagues.error = null;
      await tap(tester, find.text('Tekrar dene'));
      expect(find.text(_unreadable), findsNothing);
      expect(find.text('Devam eden ligin yok.'), findsOneWidget);
      expect((
        backend.portfolios.listRequests,
        backend.watchlists.listRequests,
        backend.markets.marketRequests,
        backend.announcements.listRequests.length,
      ), others);
    });

    testWidgets('NFR-MOB-02 her bölümün hatası kendi yerindedir', (
      tester,
    ) async {
      backend.leagues.error = _offline;
      backend.watchlists.error = _offline;
      backend.markets.error = _offline;
      backend.announcements.error = _offline;
      backend.portfolios.detailError = _offline;
      await open(tester);
      expect(find.text(_unreadable), findsNWidgets(5));
      expect(titles(tester), hasLength(5));
    });

    testWidgets('NFR-MOB-02 yenileme hatasında veri kalır, üstte şerit '
        'çıkar', (tester) async {
      await open(tester);
      backend.markets.error = _offline;
      await pullDown(tester);
      expect(find.text('Bazı bilgiler güncellenemiyor'), findsOneWidget);
      expect(find.text('BIST'), findsOneWidget);
      expect(find.text(_unreadable), findsNothing);
      backend.markets.error = null;
      await pullDown(tester);
      expect(find.byType(StaleBar), findsNothing);
    });

    testWidgets('NFR-MOB-02 aşağı çekince görünen bölümlerin hepsi okunur', (
      tester,
    ) async {
      backend.leagues.leagues = [_active(1)];
      await open(tester);
      final gate = backend.announcements.gate = Completer<void>();
      await pullDown(tester);
      expect(find.text('Ana sayfa yenileniyor'), findsOneWidget);
      expect(find.text('BIST'), findsOneWidget, reason: 'eski veri kalır');
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(RefreshBar), findsNothing);
      expect(backend.leagues.listRequests, hasLength(2));
      expect(backend.leagues.rankingRequests, hasLength(2));
      expect(backend.portfolios.listRequests, 2);
      expect(backend.portfolios.detailRequests, hasLength(2));
      expect(backend.watchlists.listRequests, 2);
      expect(backend.markets.marketRequests, 2);
      expect(backend.announcements.listRequests, hasLength(2));
      expect(backend.reports.requests, 0);
    });

    testWidgets('NFR-MOB-02 aşağı çekince ilk okuması başarısız bölüm de '
        'okunur', (tester) async {
      backend.watchlists.error = _offline;
      backend.portfolios.error = _offline;
      await open(tester);
      expect(find.text(_unreadable), findsNWidgets(2));
      backend.watchlists.error = null;
      backend.portfolios.error = null;
      await pullDown(tester);
      expect(find.text(_unreadable), findsNothing);
      expect(find.text('100.976,02 ₺'), findsOneWidget);
    });
  });

  group('Yenileme', () {
    List<int> requests() => [
      backend.leagues.listRequests.length,
      backend.portfolios.listRequests,
      backend.watchlists.listRequests,
      backend.markets.marketRequests,
      backend.announcements.listRequests.length,
    ];

    testWidgets('FR-MOB-10 başka sekmeden dönünce bölümler bir kez okunur', (
      tester,
    ) async {
      await open(tester);
      expect(requests(), everyElement(1));
      await tap(tester, find.text('Menü'));
      await tester.pump(const Duration(minutes: 3));
      expect(requests(), everyElement(1), reason: 'görünmeyen sayfa okumaz');
      await tap(tester, find.text('Ana sayfa').last);
      await tester.pump(const Duration(seconds: 1));
      expect(requests(), everyElement(2));
    });

    testWidgets('FR-MOB-10 uygulama öne gelince bölümler okunur', (
      tester,
    ) async {
      await open(tester);
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
      expect(requests(), everyElement(2));
    });

    testWidgets('FR-MOB-10 açık sayfada portföy ayardaki aralıkla, diğerleri '
        '60 saniyede bir', (tester) async {
      await open(tester);
      final before = backend.portfolios.detailRequests.length;
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 5));
      expect(backend.portfolios.detailRequests.length - before, 2);
      expect(requests(), everyElement(1));
    });

    testWidgets('FR-MOB-10 üstte ligin bölümü değişince diğerleri yeniden '
        'okunmaz', (tester) async {
      await open(tester);
      final markets = tester.element(find.byType(MarketsSection));
      backend.leagues.leagues = [_active(2), _active(1)];
      await container.read(homeLeaguesProvider.notifier).refresh();
      await tester.pumpAndSettle();
      expect(find.byType(RankRow), findsOneWidget);
      // Yeri kayan bölüm yeniden kurulmaz.
      expect(tester.element(find.byType(MarketsSection)), same(markets));
      await tester.pump(const Duration(seconds: 2));
      expect(requests().skip(1), everyElement(1));
    });
  });

  testWidgets('NFR-MOB-11 ekran okuyucu kendi satırını tek cümle okur ve '
      'açar', (tester) async {
    final semantics = tester.ensureSemantics();
    backend.leagues
      ..leagues = [_active(1)]
      ..ranking = ranking;
    await open(tester);
    expect(
      find.semantics.byLabel(
        '3. sıra, sen, 104.285,40 lira, kâr 4.285,40 lira, sıralamayı aç',
      ),
      findsOne,
    );
    expect(
      find.semantics.byLabel(RegExp(r'^2\. sıra\nMert Yıldız\n108\.020,00 ₺$')),
      findsOne,
    );
    semantics.dispose();
  });
}
