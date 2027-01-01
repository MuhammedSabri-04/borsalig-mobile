// P14 – Raporlar ekranı testleri
import 'dart:async';

import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/models/report.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/screens/reports/report_charts.dart';
import 'package:borsalig_mobile/screens/reports/reports_screen.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/refresh_bar.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/empty_api.dart';
import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/fake_settings_storage.dart';
import '../../support/pump_app.dart';
import '../../support/pump_session.dart';
import '../../support/test_users.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');
const _noTrades = 'Bugün henüz işlem yok';
const _top = [
  TopInstrument(symbol: 'THYAO', tradeCount: 38),
  TopInstrument(symbol: 'BTC', tradeCount: 31),
  TopInstrument(symbol: 'ASELS', tradeCount: 24),
  TopInstrument(symbol: 'GARAN', tradeCount: 19),
  TopInstrument(symbol: 'ETH', tradeCount: 14),
];
const _volumes = [
  MarketVolume(marketCode: 'BIST', volume: 412680),
  MarketVolume(marketCode: 'NASDAQ', volume: 98000),
];

Report _report({
  int trades = 1164,
  double volume = 510680,
  List<TopInstrument> top = _top,
  List<MarketVolume> volumes = _volumes,
}) => Report(
  activeUserCount: 1047,
  activeLeagueCount: 9,
  todayTradeCount: trades,
  todayVolume: volume,
  topInstruments: top,
  volumeByMarket: volumes,
);

void main() {
  late FakeBackend backend;
  late FakeAuthRepository auth;
  late ProviderContainer container;

  setUp(() {
    backend = FakeBackend();
    backend.reports.report = _report();
    auth = FakeAuthRepository();
  });

  Future<void> start(WidgetTester tester, {User user = marketManager}) async {
    auth.user = user;
    container = await pumpSession(
      tester,
      auth,
      savedToken: 'token-1',
      overrides: backend.overrides,
    );
  }

  /// Ana sayfanın üstüne Raporlar'ı açar.
  Future<void> open(WidgetTester tester) async {
    await start(tester);
    unawaited(container.read(routerProvider).push(Routes.reports));
    await tester.pumpAndSettle();
    expect(find.byType(ReportsScreen), findsOneWidget);
  }

  /// Sayfayı aşağı çeker, istek cevaplanana kadar beklemez.
  Future<void> pull(WidgetTester tester) async {
    await tester.fling(
      find.text('Aktif kullanıcı'),
      const Offset(0, 300),
      1000,
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  BarChartData bars(WidgetTester tester) =>
      tester.widget<BarChart>(find.byType(BarChart)).data;
  List<PieChartSectionData> slices(WidgetTester tester) =>
      tester.widget<PieChart>(find.byType(PieChart)).data.sections;

  /// Sayının altında duran ad.
  void expectNumber(WidgetTester tester, String value, String label) {
    final number = tester.getRect(find.text(value));
    final name = tester.getRect(find.text(label));
    expect(number.left, name.left, reason: label);
    expect(number.bottom, lessThanOrEqualTo(name.top), reason: label);
    expect(name.top - number.bottom, lessThan(10), reason: label);
  }

  testWidgets('FR-RPT-01 dört sayı biçimiyle ve adıyla, ikişerli iki satırda '
      'yazılır', (tester) async {
    await open(tester);
    expectNumber(tester, '1.047', 'Aktif kullanıcı');
    expectNumber(tester, '9', 'Aktif lig');
    expectNumber(tester, '1.164', 'Bugünkü işlem');
    expectNumber(tester, '510.680,00 ₺', 'Bugünkü hacim');
    Offset at(String text) => tester.getTopLeft(find.text(text));
    expect(at('Aktif kullanıcı').dy, at('Aktif lig').dy);
    expect(at('Bugünkü işlem').dy, at('Bugünkü hacim').dy);
    expect(at('Aktif kullanıcı').dx, at('Bugünkü işlem').dx);
    expect(at('Aktif lig').dx, at('Bugünkü hacim').dx);
    expect(at('Aktif kullanıcı').dy, lessThan(at('Bugünkü işlem').dy));
  });

  group('Açılış ve yenileme', () {
    testWidgets('NFR-MOB-02 ana sayfadan gelince eldeki rapor hemen görünür, '
        'sırası gelince yenilenir', (tester) async {
      await start(tester);
      expect(backend.reports.requests, 1);
      backend.reports.gate = Completer();
      unawaited(container.read(routerProvider).push(Routes.reports));
      await tester.pump();
      await tester.pump();
      expect(find.byType(ReportsScreen), findsOneWidget);
      expect(find.text('Aktif kullanıcı'), findsOneWidget);
      expect(find.byType(LoadingView), findsNothing);
      await tester.pumpAndSettle();
      expect(backend.reports.requests, 1);

      backend.reports
        ..gate = null
        ..report = _report(trades: 1165);
      await tester.pump(const Duration(seconds: 60));
      await tester.pumpAndSettle();
      expect(backend.reports.requests, 2);
      expect(find.text('1.165'), findsOneWidget);
    });

    testWidgets('FR-RPT-01 Menü\'den açılınca eldeki rapor görünürken hemen '
        'okunur', (tester) async {
      await start(tester);
      await tester.tap(find.text('Menü'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 2));
      expect(backend.reports.requests, 1);

      final gate = backend.reports.gate = Completer();
      backend.reports.report = _report(trades: 1165);
      await tester.tap(find.text('Raporlar'));
      await tester.pumpAndSettle();
      expect(find.byType(ReportsScreen), findsOneWidget);
      expect(backend.reports.requests, 2);
      expect(find.text('1.164'), findsOneWidget);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('1.165'), findsOneWidget);
    });

    testWidgets('NFR-MOB-02 rapor beklenirken gösterge, hata alınca mesaj ve '
        '"Tekrar dene"', (tester) async {
      final gate = backend.reports.gate = Completer();
      backend.reports.error = _offline;
      await open(tester);
      expect(find.byType(LoadingView), findsOneWidget);
      expect(find.text('Yükleniyor'), findsOneWidget);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('Aktif kullanıcı'), findsNothing);

      backend.reports.error = null;
      await tester.tap(find.text('Tekrar dene'));
      await tester.pumpAndSettle();
      expect(find.byType(ErrorView), findsNothing);
      expect(find.text('1.164'), findsOneWidget);
    });

    testWidgets('FR-RPT-01 aşağı çekince rapor yeniden okunur, gelen değerler '
        'yazılır', (tester) async {
      await open(tester);
      final gate = backend.reports.gate = Completer();
      // Yeni günün ilk cevabı: sayılar sıfırlanır, listeler boştur.
      backend.reports.report = _report(
        trades: 0,
        volume: 0,
        top: const [],
        volumes: const [],
      );
      await pull(tester);
      expect(find.text('Rapor yenileniyor'), findsOneWidget);
      expect(tester.getSize(find.byType(RefreshBar)).height, 64);
      expect(find.text('1.164'), findsOneWidget, reason: 'eski veri kalır');
      expect(backend.reports.requests, 2);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(RefreshBar), findsNothing);
      expect(find.text('0,00 ₺'), findsOneWidget);
      expect(find.text(_noTrades), findsOneWidget);
    });

    testWidgets('NFR-MOB-11 aşağı çekmede Flutter\'ın yuvarlak göstergesi '
        'çıkmaz', (tester) async {
      await open(tester);
      final gate = backend.reports.gate = Completer();
      await pull(tester);
      expect(find.byType(RefreshBar), findsOneWidget);
      expect(find.byType(ProgressIndicator), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      gate.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('NFR-MOB-02 yenileme hata alınca son veri kalır, ince şerit '
        'çıkar', (tester) async {
      await open(tester);
      backend.reports.error = _offline;
      await pull(tester);
      await tester.pumpAndSettle();
      expect(find.text('Rapor güncellenemiyor'), findsOneWidget);
      expect(find.text('1.164'), findsOneWidget);
      expect(find.byType(BarChart), findsOneWidget);
      expect(find.byType(ErrorView), findsNothing);

      backend.reports.error = null;
      await pull(tester);
      await tester.pumpAndSettle();
      expect(find.byType(StaleBar), findsNothing);
    });
  });

  group('Yetki', () {
    testWidgets('FR-MOB-09 "Raporlar" Menü\'de ve ana sayfada REPORT_READ '
        'olana görünür', (tester) async {
      for (final (user, count) in [
        (marketManager, 1),
        (admin, 1),
        (investor, 0),
        (viewer, 0),
      ]) {
        await start(tester, user: user);
        final reason = user.roleCode;
        expect(find.text('Raporlar'), findsNWidgets(count), reason: reason);
        await tester.tap(find.text('Menü'));
        await tester.pumpAndSettle();
        expect(find.text('Raporlar'), findsNWidgets(count), reason: reason);
      }
    });

    testWidgets('FR-RPT-04 yetkisi olmayan sayfayı açamaz, istek de atılmaz', (
      tester,
    ) async {
      await start(tester, user: investor);
      container.read(routerProvider).go(Routes.reports);
      await tester.pumpAndSettle();
      expect(find.byType(ReportsScreen), findsNothing);
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(backend.reports.requests, 0);
    });

    testWidgets(
      'FR-RPT-04 sayfa açıkken REPORT_READ kalkarsa Ana sayfa açılır, '
      '"Bugün" bölümü de yoktur',
      (tester) async {
        await open(tester);
        auth.user = User(
          id: marketManager.id,
          email: marketManager.email,
          displayName: marketManager.displayName,
          roleCode: marketManager.roleCode,
          permissions: {...marketManager.permissions}
            ..remove(Permissions.reportRead),
        );
        await refreshPermissions(tester, container);
        expect(find.byType(ReportsScreen), findsNothing);
        expect(find.byType(DashboardScreen), findsOneWidget);
        expect(find.text('Raporlara git'), findsNothing);
        expect(find.text('Raporlar'), findsNothing);
      },
    );

    testWidgets('FR-MOB-13 geliştirici modunda sayfa yetkisiz açılır, 403\'ün '
        'mesajı görünür, istek yinelenmez', (tester) async {
      const message = 'Bu işlem için yetkiniz yok';
      final empty = emptyApi();
      var requests = 0;
      container = await pumpSession(
        tester,
        FakeAuthRepository(user: viewer),
        savedToken: 'token-1',
        settings: FakeSettingsStorage(developerMode: true),
        // Gerçek repository: 403'ü oturum katmanı görsün.
        api: FakeHttpAdapter((request) {
          if (request.path != '/admin/reports') {
            return empty.fetch(request, null, null);
          }
          requests++;
          return errorAnswer(403, '1006', message);
        }),
      );
      unawaited(container.read(routerProvider).push(Routes.reports));
      await tester.pumpAndSettle();
      expect(find.byType(ReportsScreen), findsOneWidget);
      expect(find.byType(ErrorView), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text(message),
        ),
        findsOneWidget,
      );
      await tester.pump(const Duration(minutes: 3));
      await tester.pumpAndSettle();
      expect(requests, 1);
    });
  });

  group('Çubuk grafik', () {
    testWidgets('FR-RPT-01 varlıklar backend\'in sırasıyla, ilki en üstte ve '
        'en uzun çubukla çizilir', (tester) async {
      await open(tester);
      expect(find.text('Bugün en çok işlem gören varlıklar'), findsOneWidget);
      final BarChartData(:barGroups, :maxY, :minY) = bars(tester);
      expect(
        [for (final group in barGroups) group.barRods.single.toY],
        [38, 31, 24, 19, 14],
      );
      expect((minY, maxY), (0, 38));
      expect({for (final group in barGroups) group.barRods.single.width}, {24});

      // Her satırda solda sembol, sağda sayı; satırlar yukarıdan aşağı.
      var previous = 0.0;
      for (final item in _top) {
        final symbol = tester.getRect(find.text(item.symbol));
        final count = tester.getRect(find.text('${item.tradeCount}'));
        expect(symbol.center.dy, greaterThan(previous), reason: item.symbol);
        expect(symbol.center.dy, closeTo(count.center.dy, 1));
        expect(symbol.right, lessThan(count.left));
        // Yazı düz durur: genişliği yüksekliğinden büyüktür.
        expect(symbol.width, greaterThan(symbol.height));
        previous = symbol.center.dy;
      }
    });

    testWidgets('FR-RPT-01 tek varlık tek çubuktur, grafik satır sayısı kadar '
        'yüksektir', (tester) async {
      await open(tester);
      final five = tester.getSize(find.byType(BarChart)).height;
      backend.reports.report = _report(top: _top.sublist(0, 1));
      await pull(tester);
      await tester.pumpAndSettle();
      expect(bars(tester).barGroups, hasLength(1));
      expect(tester.getSize(find.byType(BarChart)).height, five / 5);
    });
  });

  testWidgets('NFR-MOB-01 iki kat yazıda çubukların adları üst üste binmez', (
    tester,
  ) async {
    await pumpApp(
      tester,
      ListView(children: const [TopInstrumentsChart(items: _top)]),
      textScale: 2,
    );
    for (var i = 1; i < _top.length; i++) {
      expect(
        tester.getRect(find.text(_top[i].symbol)).top,
        greaterThanOrEqualTo(
          tester.getRect(find.text(_top[i - 1].symbol)).bottom,
        ),
        reason: _top[i].symbol,
      );
    }
  });

  group('Pasta grafik', () {
    testWidgets('FR-RPT-01 dilimler hacim değeriyle ve piyasanın rengiyle '
        'çizilir, yanında ad ve tutar yazar', (tester) async {
      await open(tester);
      expect(find.text('Bugünkü hacmin piyasalara dağılımı'), findsOneWidget);
      final colors = AppColors.of(tester.element(find.byType(PieChart)));
      expect(
        [for (final slice in slices(tester)) (slice.value, slice.color)],
        [
          (412680, colors.marketColor('BIST')),
          (98000, colors.marketColor('NASDAQ')),
        ],
      );
      expect(slices(tester).any((slice) => slice.showTitle), isFalse);
      expect(find.text('Borsa İstanbul'), findsOneWidget);
      expect(find.text('412.680,00 ₺'), findsOneWidget);
      expect(find.text('NASDAQ'), findsOneWidget);
      expect(find.text('98.000,00 ₺'), findsOneWidget);
      expect(
        tester.getRect(find.text('Borsa İstanbul')).left,
        greaterThan(tester.getRect(find.byType(PieChart)).right),
      );
      // Renk karesi dilimle aynı renktedir.
      final squares = tester.widgetList<ColoredBox>(
        find.descendant(
          of: find.byType(MarketVolumeChart),
          matching: find.byType(ColoredBox),
        ),
      );
      expect(
        [for (final square in squares) square.color],
        [colors.marketColor('BIST'), colors.marketColor('NASDAQ')],
      );
      expect(find.textContaining('%'), findsNothing);
    });

    testWidgets('FR-RPT-01 tek piyasa tam daire ve tek açıklama satırıdır', (
      tester,
    ) async {
      backend.reports.report = _report(
        volume: 98000,
        volumes: _volumes.sublist(1),
      );
      await open(tester);
      expect(slices(tester).single.value, 98000);
      expect(find.text('NASDAQ'), findsOneWidget);
      // Dört sayıdaki hacim ve açıklama.
      expect(find.text('98.000,00 ₺'), findsNWidgets(2));
      expect(find.text('Borsa İstanbul'), findsNothing);
    });

    testWidgets('FR-RPT-01 piyasa adları gelmezse kod yazılır, sayfa '
        'beklemez', (tester) async {
      backend.markets.gate = Completer();
      await open(tester);
      expect(find.text('BIST'), findsOneWidget);
      expect(find.text('412.680,00 ₺'), findsOneWidget);
      backend.markets.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('BIST'), findsNothing);
      expect(find.text('Borsa İstanbul'), findsOneWidget);

      backend.markets.error = _offline;
      await open(tester);
      expect(find.text('BIST'), findsOneWidget);
      expect(find.byType(ErrorView), findsNothing);
    });

    testWidgets('FR-RPT-01 listede olmayan piyasanın kodu ve varsayılan rengi '
        'görünür', (tester) async {
      backend.reports.report = _report(
        volumes: const [MarketVolume(marketCode: 'BOND', volume: 510680)],
      );
      await open(tester);
      expect(find.text('BOND'), findsOneWidget);
      final colors = AppColors.of(tester.element(find.byType(PieChart)));
      expect(slices(tester).single.color, colors.onBadgeGray);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('FR-RPT-01 iki liste de boşsa "işlem yok" yazar, sayılar durur', (
    tester,
  ) async {
    // Sayıya bakılmaz: işlem sayısı dolu olsa da karar listelerindir.
    backend.reports.report = _report(top: const [], volumes: const []);
    await open(tester);
    expect(find.text(_noTrades), findsOneWidget);
    expect(find.text('1.164'), findsOneWidget);
    expect(find.text('Bugünkü hacim'), findsOneWidget);
    expect(find.byType(BarChart), findsNothing);
    expect(find.byType(PieChart), findsNothing);
    expect(find.text('Bugün en çok işlem gören varlıklar'), findsNothing);
    expect(find.text('Bugünkü hacmin piyasalara dağılımı'), findsNothing);
  });

  testWidgets('FR-RPT-01 listelerden biri doluysa sadece o çizilir', (
    tester,
  ) async {
    backend.reports.report = _report(volumes: const []);
    await open(tester);
    expect(find.byType(BarChart), findsOneWidget);
    expect(find.byType(PieChart), findsNothing);
    expect(find.text(_noTrades), findsNothing);

    backend.reports.report = _report(top: const []);
    await pull(tester);
    await tester.pumpAndSettle();
    expect(find.byType(BarChart), findsNothing);
    expect(find.byType(PieChart), findsOneWidget);
    expect(find.text(_noTrades), findsNothing);
  });

  testWidgets('NFR-MOB-11 grafikler ekran okuyucuya birer cümledir', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    backend.reports.report = _report(
      top: const [
        TopInstrument(symbol: 'THYAO', tradeCount: 38),
        TopInstrument(symbol: 'BTC', tradeCount: 21),
      ],
    );
    await open(tester);
    expect(
      find.bySemanticsLabel('En çok işlem gören varlıklar: THYAO 38, BTC 21'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        'Hacim: Borsa İstanbul 412.680,00 lira, NASDAQ 98.000,00 lira',
      ),
      findsOneWidget,
    );
    // Yazılar ayrıca tek tek okunmaz.
    expect(find.bySemanticsLabel('THYAO'), findsNothing);
    expect(find.bySemanticsLabel('NASDAQ'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('1.047\nAktif kullanıcı')), findsOne);
    semantics.dispose();
  });

  testWidgets('NFR-MOB-11 grafiklere dokunulmaz, animasyonu kapalı cihazda '
      'geçiş yoktur', (tester) async {
    for (final animations in [false, true]) {
      await pumpApp(
        tester,
        ListView(
          children: [
            const TopInstrumentsChart(items: _top),
            MarketVolumeChart(items: _volumes, nameOf: (code) => code),
          ],
        ),
        animations: animations,
      );
      final bar = tester.widget<BarChart>(find.byType(BarChart));
      final pie = tester.widget<PieChart>(find.byType(PieChart));
      expect(bar.data.barTouchData.enabled, isFalse);
      expect(pie.data.pieTouchData.enabled, isFalse);
      expect(bar.duration == Duration.zero, !animations);
      expect(pie.duration == Duration.zero, !animations);
    }
  });
}
