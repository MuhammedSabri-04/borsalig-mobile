// P05 – Varlık detayı ekranı testleri, P06 – "Al", "Sat" ve pozisyon,
// P08 – takip ve alarm bağlantıları
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/providers/instrument_providers.dart';
import 'package:borsalig_mobile/providers/market_providers.dart';
import 'package:borsalig_mobile/providers/portfolio_providers.dart';
import 'package:borsalig_mobile/screens/alerts/alert_form_screen.dart';
import 'package:borsalig_mobile/screens/markets/instrument_detail_screen.dart';
import 'package:borsalig_mobile/screens/markets/markets_screen.dart';
import 'package:borsalig_mobile/screens/markets/price_chart.dart';
import 'package:borsalig_mobile/screens/trading/order_screen.dart';
import 'package:borsalig_mobile/screens/watchlist/add_to_watchlist_screen.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/refresh_bar.dart';
import 'package:borsalig_mobile/widgets/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/fake_instrument_repository.dart';
import '../../support/fake_market_repository.dart';
import '../../support/fake_settings_storage.dart';
import '../../support/pump_app.dart';
import '../../support/pump_session.dart';
import '../../support/test_market_data.dart';
import '../../support/test_portfolio_data.dart';
import '../../support/test_users.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');

void main() {
  late FakeInstrumentRepository repository;
  late FakeMarketRepository marketRepository;

  setUp(() {
    repository = FakeInstrumentRepository(prices: pricePoints(60));
    marketRepository = FakeMarketRepository();
  });

  Future<void> pumpDetail(WidgetTester tester, int id) => pumpApp(
    tester,
    InstrumentDetailScreen(id: id),
    overrides: [
      instrumentRepositoryProvider.overrideWithValue(repository),
      marketRepositoryProvider.overrideWithValue(marketRepository),
    ],
  );

  /// Bütün uygulama, Piyasalar sekmesi açık.
  Future<void> pumpMarkets(WidgetTester tester) async {
    await pumpSession(
      tester,
      FakeAuthRepository(user: viewer),
      savedToken: 'token-1',
      overrides: [
        instrumentRepositoryProvider.overrideWithValue(repository),
        marketRepositoryProvider.overrideWithValue(marketRepository),
      ],
    );
    // Ana sayfanın bir bölümü de bu adı taşır, alt menüdeki sondadır.
    await tester.tap(find.text('Piyasalar').last);
    await tester.pumpAndSettle();
  }

  testWidgets('FR-MKT-04 ad, fiyat, piyasa, para birimi ve sektör görünür', (
    tester,
  ) async {
    await pumpDetail(tester, 8);
    await tester.pumpAndSettle();
    expect(find.text('AAPL'), findsOneWidget);
    expect(find.text('Apple'), findsOneWidget);
    expect(find.text('6.842,15 ₺'), findsOneWidget);
    expect(find.text('NASDAQ, USD'), findsOneWidget);
    expect(find.text('Teknoloji'), findsOneWidget);
    expect(find.byType(StatusBadge), findsNothing);
  });

  testWidgets('FR-SIM-01 piyasanın durumu ve saatleri fiyatın yanındadır', (
    tester,
  ) async {
    await pumpDetail(tester, thyao.id);
    await tester.pumpAndSettle();
    expect(find.text('BIST açık'), findsOneWidget);
    expect(find.text('10:00–18:00, hafta sonu kapalı'), findsOneWidget);

    // Durum ekran açıkken değişirse bir dakika içinde güncellenir.
    marketRepository.markets = [market('BIST', isOpen: false)];
    await tester.pump(const Duration(seconds: 60));
    await tester.pump();
    expect(find.text('BIST kapalı'), findsOneWidget);
  });

  testWidgets('FR-MKT-04 pasif varlıkta rozet vardır, piyasa listede yoksa '
      'durum yazılmaz', (tester) async {
    repository.instruments = [
      instrument(5, 'ESKI', marketCode: 'OLD', active: false),
    ];
    await pumpDetail(tester, 5);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(StatusBadge, 'Pasif'), findsOneWidget);
    expect(find.text('OLD'), findsOneWidget);
    expect(find.textContaining('açık'), findsNothing);
    expect(find.textContaining('kapalı'), findsNothing);
  });

  testWidgets('FR-MKT-05 aralık seçilince o kadar kayıt istenir', (
    tester,
  ) async {
    await pumpDetail(tester, thyao.id);
    await tester.pumpAndSettle();
    for (final label in ['Son 240 kayıt', 'Son 1.000 kayıt', 'Son 60 kayıt']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(find.byType(PriceChart), findsOneWidget);
    }
    expect(
      [for (final request in repository.priceRequests) request.limit],
      [60, 240, 1000, 60],
    );
    expect(repository.detailRequests, hasLength(1));
  });

  testWidgets('FR-MKT-05 grafik okunamazsa fiyat görünür kalır', (
    tester,
  ) async {
    repository.pricesError = _offline;
    await pumpDetail(tester, thyao.id);
    await tester.pumpAndSettle();
    expect(find.text('318,40 ₺'), findsOneWidget);
    expect(find.byType(ErrorView), findsOneWidget);

    repository.pricesError = null;
    await tester.ensureVisible(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.byType(PriceChart), findsOneWidget);
    expect(repository.detailRequests, hasLength(1));
  });

  testWidgets('NFR-MOB-02 ilk yüklemede gösterge, hatada Tekrar dene', (
    tester,
  ) async {
    final gate = repository.gate = Completer<void>();
    await pumpDetail(tester, thyao.id);
    await tester.pump();
    expect(find.byType(LoadingView), findsOneWidget);
    // Üç istek birbirini beklemeden başlar.
    expect(repository.detailRequests, hasLength(1));
    expect(repository.priceRequests, hasLength(1));
    expect(marketRepository.marketRequests, 1);

    repository.gate = null;
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('THYAO'), findsOneWidget);
  });

  testWidgets('NFR-MOB-02 bağlantı hatasından sonra fiyat ve grafik gelir', (
    tester,
  ) async {
    repository.error = _offline;
    await pumpDetail(tester, thyao.id);
    await tester.pumpAndSettle();
    expect(find.text('Sunucuya ulaşılamadı'), findsOneWidget);

    repository.error = null;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('318,40 ₺'), findsOneWidget);
    expect(find.byType(PriceChart), findsOneWidget);
  });

  testWidgets('FR-MKT-04 olmayan varlıkta hata görünür, geri oku çalışır', (
    tester,
  ) async {
    await pumpMarkets(tester);
    // Liste geldikten sonra varlık silinmiş.
    repository.instruments = [
      for (final item in instruments)
        if (item.id != thyao.id) item,
    ];
    await tester.tap(find.text('THYAO'));
    await tester.pumpAndSettle();
    expect(find.text('Kayıt bulunamadı'), findsOneWidget);
    expect(find.text('Varlık bulunamadı'), findsOneWidget);

    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    expect(find.byType(MarketsScreen), findsOneWidget);
  });

  testWidgets('FR-MOB-10 fiyat yenilenir, hatada son fiyat kalır', (
    tester,
  ) async {
    await pumpDetail(tester, thyao.id);
    await tester.pumpAndSettle();
    repository.setPrice(thyao.id, 320);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(find.text('320,00 ₺'), findsOneWidget);

    repository.error = _offline;
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(find.byType(StaleBar), findsOneWidget);
    expect(find.text('320,00 ₺'), findsOneWidget);
    expect(find.byType(PriceChart), findsOneWidget);

    repository.error = null;
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(find.byType(StaleBar), findsNothing);
  });

  testWidgets('FR-MOB-10 varlık ekran açıkken silinirse eski fiyat kalmaz', (
    tester,
  ) async {
    await pumpDetail(tester, thyao.id);
    await tester.pumpAndSettle();
    final all = repository.instruments;
    repository.instruments = const [];
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(find.text('Varlık bulunamadı'), findsOneWidget);
    expect(find.text('318,40 ₺'), findsNothing);

    final before = repository.detailRequests.length;
    await tester.pump(const Duration(minutes: 1));
    expect(repository.detailRequests, hasLength(before));

    repository.instruments = all;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('318,40 ₺'), findsOneWidget);
  });

  testWidgets('FR-MOB-10 detay açıkken liste, dönünce detay istek atmaz', (
    tester,
  ) async {
    await pumpMarkets(tester);
    await tester.tap(find.text('THYAO'));
    await tester.pumpAndSettle();
    expect(find.byType(InstrumentDetailScreen), findsOneWidget);
    // Alt sayfada alt menü yoktur.
    expect(find.byType(NavigationBar), findsNothing);

    final listBefore = repository.listRequests.length;
    await tester.pump(const Duration(seconds: 20));
    expect(repository.listRequests, hasLength(listBefore));
    expect(repository.detailRequests.length, greaterThan(1));

    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    // Liste beklemeden bir kez yenilenir.
    expect(repository.listRequests, hasLength(listBefore + 1));
    final detailBefore = repository.detailRequests.length;
    final pricesBefore = repository.priceRequests.length;
    await tester.pump(const Duration(minutes: 2));
    expect(repository.detailRequests, hasLength(detailBefore));
    expect(repository.priceRequests, hasLength(pricesBefore));
  });

  testWidgets('FR-MOB-10 uygulama arkadayken detay istek atmaz', (
    tester,
  ) async {
    await pumpDetail(tester, thyao.id);
    await tester.pumpAndSettle();
    for (final state in <AppLifecycleState>[.inactive, .hidden, .paused]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump(const Duration(minutes: 5));
    expect(repository.detailRequests, hasLength(1));
    expect(repository.priceRequests, hasLength(1));

    for (final state in <AppLifecycleState>[.hidden, .inactive, .resumed]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    expect(repository.detailRequests, hasLength(2));
    expect(repository.priceRequests, hasLength(2));
  });

  testWidgets('FR-MKT-04 geri tuşu listeye aynı yere döner', (tester) async {
    repository.instruments = manyInstruments(20);
    await pumpMarkets(tester);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    final top = tester.getTopLeft(find.text('V012'));

    await tester.tap(find.text('V012'));
    await tester.pumpAndSettle();
    expect(find.text('V012 şirketi'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('V012')), top);
  });

  testWidgets('FR-MKT-04 aramadan detaya gidip dönünce klavye açılmaz', (
    tester,
  ) async {
    await pumpMarkets(tester);
    await tester.showKeyboard(find.byType(TextField));
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.tap(find.text('THYAO'));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(MarketsScreen), findsOneWidget);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  group('Emir ve pozisyon', () {
    late FakeBackend backend;

    setUp(() => backend = FakeBackend());

    Future<ProviderContainer> open(
      WidgetTester tester, {
      FakeAuthRepository? auth,
      bool developerMode = false,
      int id = 1,
    }) async {
      final container = await pumpSession(
        tester,
        auth ?? FakeAuthRepository(),
        savedToken: 'token-1',
        settings: FakeSettingsStorage(developerMode: developerMode),
        overrides: backend.overrides,
      );
      unawaited(container.read(routerProvider).push(Routes.instrument(id)));
      await tester.pumpAndSettle();
      return container;
    }

    testWidgets(
      'FR-TRD-17 Yatırımcı "Al" ve "Sat"ı görür, yönü seçili açılır',
      (tester) async {
        await open(tester);
        for (final (button, available) in [
          ('Al', 'Kullanılabilir nakit: 16.194,67 ₺'),
          ('Sat', 'Satabileceğin: 80 adet'),
        ]) {
          await tester.tap(find.text(button));
          await tester.pumpAndSettle();
          expect(find.byType(OrderScreen), findsOneWidget);
          expect(find.text(available), findsOneWidget);
          await tester.tap(find.byTooltip('Geri'));
          await tester.pumpAndSettle();
        }
      },
    );

    testWidgets('FR-TRD-17 İzleyici "Al" ve "Sat"ı görmez, portföy isteği '
        'atılmaz', (tester) async {
      await open(tester, auth: FakeAuthRepository(user: viewer));
      expect(find.text('318,40 ₺'), findsOneWidget);
      expect(find.text('Al'), findsNothing);
      expect(find.text('Sat'), findsNothing);
      expect(find.textContaining('portföyünde'), findsNothing);
      await tester.pump(const Duration(seconds: 30));
      expect(backend.portfolios.listRequests, 0);
      expect(backend.portfolios.detailRequests, isEmpty);
    });

    testWidgets('FR-TRD-17 ekran açıkken yetki kalkarsa butonlar kaybolur', (
      tester,
    ) async {
      final auth = FakeAuthRepository();
      final container = await open(tester, auth: auth);
      expect(find.text('Al'), findsOneWidget);
      auth.user = viewer;
      await refreshPermissions(tester, container);
      expect(find.byType(InstrumentDetailScreen), findsOneWidget);
      expect(find.text('Al'), findsNothing);
      expect(find.text('Sat'), findsNothing);
      expect(find.textContaining('portföyünde'), findsNothing);
    });

    testWidgets('FR-MOB-13 geliştirici modunda butonlar işaretli görünür', (
      tester,
    ) async {
      await open(
        tester,
        auth: FakeAuthRepository(user: viewer),
        developerMode: true,
      );
      expect(find.text('Al'), findsOneWidget);
      // İki bağlantı ve buton çifti, ayrı ayrı işaretli.
      final tags = find.text('geliştirici');
      expect(tags, findsNWidgets(3));
      for (var i = 0; i < 3; i++) {
        expect(
          tester.getRect(tags.at(i)).right,
          lessThan(tester.view.physicalSize.width),
        );
      }
      expect(backend.portfolios.listRequests, 0);
    });

    testWidgets('FR-TRD-11 pasif varlıkta buton yok, kapalı piyasada var', (
      tester,
    ) async {
      backend.instruments.instruments = [
        instrument(1, 'THYAO', active: false),
        instrument(2, 'AKBNK'),
      ];
      backend.setBistOpen(false);
      await open(tester);
      expect(find.text('Al'), findsNothing);
      await open(tester, id: 2);
      expect(find.text('BIST kapalı'), findsOneWidget);
      expect(find.text('Al'), findsOneWidget);
      expect(find.text('Sat'), findsOneWidget);
    });

    testWidgets('FR-PRT-02 pozisyon satırı seçili portföydendir', (
      tester,
    ) async {
      backend.portfolios
        ..portfolios = [personal, campusLeague]
        ..details[campusLeague.id] = portfolio(
          campusLeague.id,
          holdings: [holding(1, 'THYAO', quantity: 1250)],
        );
      final container = await open(tester);
      expect(find.text('Kişisel portföyünde 80 adet'), findsOneWidget);

      container
          .read(selectedPortfolioIdProvider.notifier)
          .select(campusLeague.id);
      await tester.pumpAndSettle();
      expect(find.text('Kampüs Ligi portföyünde 1.250 adet'), findsOneWidget);
    });

    testWidgets('FR-PRT-02 pozisyon yoksa satır yoktur', (tester) async {
      await open(tester, id: 2);
      expect(find.textContaining('portföyünde'), findsNothing);
      expect(find.text('Al'), findsOneWidget);
    });

    Future<void> tapLink(WidgetTester tester, String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    testWidgets('FR-MKT-04 iki bağlantı varlığın kendi formunu açar', (
      tester,
    ) async {
      await open(tester);
      await tapLink(tester, 'Takip listesine ekle');
      expect(
        tester
            .widget<AddToWatchlistScreen>(find.byType(AddToWatchlistScreen))
            .instrumentId,
        thyao.id,
      );
      await tester.tap(find.byTooltip('Geri'));
      await tester.pumpAndSettle();

      await tapLink(tester, 'Alarm kur');
      expect(
        tester
            .widget<AlertFormScreen>(find.byType(AlertFormScreen))
            .instrumentId,
        thyao.id,
      );
      await tester.tap(find.byTooltip('Geri'));
      await tester.pumpAndSettle();
      expect(find.byType(InstrumentDetailScreen), findsOneWidget);
    });

    testWidgets('FR-ALR-01 pasif varlıkta "Alarm kur" yok, listeye '
        'eklenebilir', (tester) async {
      backend.instruments.instruments = [instrument(1, 'THYAO', active: false)];
      await open(tester);
      expect(find.text('Alarm kur'), findsNothing);
      expect(find.text('Takip listesine ekle'), findsOneWidget);
    });

    testWidgets('FR-WCH-08 "Takip listesine ekle" sadece Yatırımcıda '
        'görünür', (tester) async {
      for (final user in [investor, viewer, marketManager, admin]) {
        await open(tester, auth: FakeAuthRepository(user: user));
        expect(
          find.text('Takip listesine ekle'),
          user == investor ? findsOneWidget : findsNothing,
          reason: user.roleCode,
        );
      }
    });

    testWidgets('FR-ALR-09 "Alarm kur" sadece Yatırımcıda görünür, yetki '
        'kalkınca kaybolur', (tester) async {
      for (final user in [viewer, marketManager, admin]) {
        await open(tester, auth: FakeAuthRepository(user: user));
        expect(find.text('Alarm kur'), findsNothing, reason: user.roleCode);
      }
      final auth = FakeAuthRepository();
      final container = await open(tester, auth: auth);
      expect(find.text('Alarm kur'), findsOneWidget);
      auth.user = viewer;
      await refreshPermissions(tester, container);
      expect(find.byType(InstrumentDetailScreen), findsOneWidget);
      expect(find.text('Alarm kur'), findsNothing);
      expect(find.text('Takip listesine ekle'), findsNothing);
    });
  });
}
