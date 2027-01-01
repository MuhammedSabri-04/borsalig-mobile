// P05 – Piyasalar ekranı testleri, P08 – yeni satır alanları
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/instrument_filter.dart';
import 'package:borsalig_mobile/providers/instrument_providers.dart';
import 'package:borsalig_mobile/providers/market_providers.dart';
import 'package:borsalig_mobile/screens/markets/markets_screen.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/instrument_row.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/refresh_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_instrument_repository.dart';
import '../../support/fake_market_repository.dart';
import '../../support/pump_app.dart';
import '../../support/pump_session.dart';
import '../../support/test_market_data.dart';
import '../../support/test_users.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');
const _searchDelay = Duration(milliseconds: 400);

void main() {
  late FakeInstrumentRepository repository;
  late FakeMarketRepository marketRepository;

  setUp(() {
    repository = FakeInstrumentRepository();
    marketRepository = FakeMarketRepository();
  });

  Future<void> pumpScreen(WidgetTester tester, {Size size = normalPhone}) =>
      pumpApp(
        tester,
        const MarketsScreen(),
        size: size,
        overrides: [
          instrumentRepositoryProvider.overrideWithValue(repository),
          marketRepositoryProvider.overrideWithValue(marketRepository),
        ],
      );

  /// Ekranda görünen varlıkların sembolleri.
  List<String> symbols(WidgetTester tester) => [
    for (final row in tester.widgetList<InstrumentRow>(
      find.byType(InstrumentRow),
    ))
      row.symbol,
  ];

  InstrumentFilter lastFilter() => repository.listRequests.last.filter;

  testWidgets('FR-MKT-01 seçili piyasanın adı ve işlem saatleri görünür', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();
    expect(find.textContaining('Borsa İstanbul'), findsNothing);

    await tester.tap(find.widgetWithText(InkWell, 'NASDAQ').first);
    await tester.pumpAndSettle();
    expect(find.text('NASDAQ: 17:30–23:59, hafta sonu kapalı'), findsOneWidget);
    expect(symbols(tester), ['AAPL']);
  });

  testWidgets('FR-SIM-01 piyasaların durumu süzgeçte yazar', (tester) async {
    marketRepository.markets = [...markets, market('OLD', active: false)];
    await pumpScreen(tester);
    await tester.pumpAndSettle();
    expect(find.text('Açık'), findsNWidgets(3));
    expect(find.text('Kapalı'), findsOneWidget);
    expect(find.text('Pasif'), findsOneWidget);
  });

  testWidgets('FR-MKT-02 bütün varlıklar sembol, ad ve fiyatla listelenir', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();
    expect(symbols(tester), hasLength(instruments.length));
    expect(find.text('Türk Hava Yolları'), findsOneWidget);
    expect(find.text('318,40'), findsOneWidget);
    expect(find.text('43,1234'), findsOneWidget);
  });

  testWidgets('FR-MKT-03 yazma bitince tek istek gider', (tester) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();
    for (final text in ['t', 'tü', 'tür']) {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(repository.listRequests, hasLength(1));
    await tester.pump(_searchDelay);
    await tester.pumpAndSettle();
    expect(repository.listRequests, hasLength(2));
    expect(lastFilter(), const InstrumentFilter(query: 'tür'));
    expect(symbols(tester), ['THYAO']);
  });

  testWidgets('FR-MKT-03 klavyede ara deyince beklenmez', (tester) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'akbank');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    await tester.pump();
    expect(symbols(tester), ['AKBNK']);
    await tester.pump(_searchDelay);
    expect(repository.listRequests, hasLength(2));
  });

  testWidgets('FR-MKT-03 arama, piyasa ve sektör birlikte uygulanır', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();
    // Arama beklerken piyasa seçilirse yazılan metin kaybolmaz.
    await tester.enterText(find.byType(TextField), 'a');
    await tester.tap(find.widgetWithText(InkWell, 'BIST').first);
    await tester.pumpAndSettle();
    expect(
      lastFilter(),
      const InstrumentFilter(marketCode: 'BIST', query: 'a'),
    );

    await tester.tap(find.text('Tüm sektörler'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bankacılık'));
    await tester.pumpAndSettle();
    expect(
      lastFilter(),
      const InstrumentFilter(marketCode: 'BIST', sectorId: 2, query: 'a'),
    );
    expect(symbols(tester), ['AKBNK']);

    await tester.tap(find.byTooltip('Aramayı temizle'));
    await tester.pumpAndSettle();
    expect(
      lastFilter(),
      const InstrumentFilter(marketCode: 'BIST', sectorId: 2),
    );
    expect(find.byTooltip('Aramayı temizle'), findsNothing);
  });

  testWidgets('NFR-MOB-02 sonuç yoksa filtreler tek düğmeyle temizlenir', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(InkWell, 'FX').first);
    await tester.enterText(find.byType(TextField), 'yok böyle');
    await tester.pump(_searchDelay);
    await tester.pumpAndSettle();
    expect(find.text('Aramana uyan varlık yok'), findsOneWidget);

    await tester.tap(find.text('Filtreleri temizle'));
    await tester.pumpAndSettle();
    expect(symbols(tester), hasLength(instruments.length));
    expect(lastFilter(), const InstrumentFilter());
    expect(find.text('yok böyle'), findsNothing);
  });

  testWidgets('FR-MOB-14 önceki aramanın geç gelen cevabı görünmez', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    final slow = repository.gate = Completer<void>();
    await tester.enterText(find.byType(TextField), 'akbank');
    await tester.pump(_searchDelay);
    repository.gate = null;
    await tester.enterText(find.byType(TextField), 'bitcoin');
    await tester.pump(_searchDelay);
    await tester.pumpAndSettle();
    expect(symbols(tester), ['BTC']);

    slow.complete();
    await tester.pumpAndSettle();
    expect(symbols(tester), ['BTC']);
  });

  testWidgets('FR-MOB-14 süzgeç değişince liste baştan başlar', (tester) async {
    repository.instruments = manyInstruments(60);
    await pumpScreen(tester);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -1500));
    await tester.pumpAndSettle();
    expect(repository.listRequests.last.page, greaterThan(0));
    expect(find.text('V000'), findsNothing);

    await tester.tap(find.widgetWithText(InkWell, 'BIST').first);
    await tester.pumpAndSettle();
    expect(find.text('V000'), findsOneWidget);
  });

  testWidgets('NFR-MOB-02 ilk yüklemede süzgeçler yerinde, satırlar iskelet', (
    tester,
  ) async {
    final gate = repository.gate = Completer<void>();
    marketRepository.gate = gate;
    await pumpScreen(tester);
    await tester.pump();
    expect(find.byType(LoadingView), findsOneWidget);
    expect(find.text('Tümü'), findsOneWidget);
    expect(find.text('Tüm sektörler'), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(LoadingView), findsNothing);
    expect(find.byType(InstrumentRow), findsWidgets);
  });

  testWidgets('NFR-MOB-02 liste hatasında Tekrar dene hepsini yükler', (
    tester,
  ) async {
    repository.error = _offline;
    marketRepository.error = _offline;
    await pumpScreen(tester);
    await tester.pumpAndSettle();
    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text('Süzgeç okunamadı'), findsOneWidget);

    repository.error = null;
    marketRepository.error = null;
    await tester.tap(find.widgetWithText(FilledButton, 'Tekrar dene'));
    await tester.pumpAndSettle();
    expect(symbols(tester), hasLength(instruments.length));
    expect(find.text('Süzgeç okunamadı'), findsNothing);
    expect(find.text('NASDAQ'), findsWidgets);
  });

  testWidgets('NFR-MOB-02 süzgeç okunamazsa liste çalışır', (tester) async {
    marketRepository.error = _offline;
    await pumpScreen(tester);
    await tester.pumpAndSettle();
    expect(symbols(tester), hasLength(instruments.length));

    marketRepository.error = null;
    await tester.tap(find.widgetWithText(TextButton, 'Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('Süzgeç okunamadı'), findsNothing);
    expect(find.text('Tüm sektörler'), findsOneWidget);
    expect(repository.listRequests, hasLength(1));
  });

  testWidgets('FR-MOB-10 yenileme hatasında fiyatlar kalır, sonra şerit '
      'kalkar', (tester) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    repository.error = _offline;
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(find.text('Fiyatlar güncellenemiyor'), findsOneWidget);
    expect(find.text('318,40'), findsOneWidget);

    repository
      ..error = null
      ..setPrice(thyao.id, 319);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(find.byType(StaleBar), findsNothing);
    expect(find.text('319,00'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_upward), findsOneWidget);
  });

  testWidgets('FR-MOB-10 başka sekmedeyken istek gitmez, arama korunur', (
    tester,
  ) async {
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
    await tester.enterText(find.byType(TextField), 'tür');
    await tester.pump(_searchDelay);
    await tester.pumpAndSettle();
    expect(symbols(tester), ['THYAO']);

    await tester.tap(find.text('Menü'));
    await tester.pumpAndSettle();
    final before = repository.listRequests.length;
    await tester.pump(const Duration(minutes: 2));
    expect(repository.listRequests, hasLength(before));
    expect(marketRepository.marketRequests, 1);

    await tester.tap(find.text('Piyasalar').last);
    await tester.pumpAndSettle();
    expect(repository.listRequests, hasLength(before + 1));
    expect(symbols(tester), ['THYAO']);
    expect(find.text('tür'), findsOneWidget);
  });
}
