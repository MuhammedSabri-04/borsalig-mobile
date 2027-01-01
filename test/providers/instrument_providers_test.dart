// P05 – Yenileme, sayfalama ve fiyat yönü testleri, P09B – yenilemede bekleyen sayfa
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/instrument_filter.dart';
import 'package:borsalig_mobile/models/priced_instrument.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/providers/instrument_providers.dart';
import 'package:borsalig_mobile/providers/market_providers.dart';
import 'package:borsalig_mobile/providers/paged_notifier.dart';
import 'package:borsalig_mobile/providers/settings_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_instrument_repository.dart';
import '../support/fake_market_repository.dart';
import '../support/fake_settings_storage.dart';
import '../support/test_market_data.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');
const _notFound = ApiException(status: 404, message: 'Varlık bulunamadı');

void main() {
  late FakeInstrumentRepository repository;
  late FakeMarketRepository marketRepository;
  late ProviderContainer container;

  final list = instrumentsProvider(const InstrumentFilter());
  final detail = instrumentProvider(thyao.id);

  setUp(() {
    repository = FakeInstrumentRepository();
    marketRepository = FakeMarketRepository();
  });

  /// [body] bitince provider'lar kapatılır, yoksa Timer'lar açık kalırdı.
  void providerTest(
    String name,
    Future<void> Function(WidgetTester tester) body,
  ) => testWidgets(name, (tester) async {
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        settingsStorageProvider.overrideWithValue(
          FakeSettingsStorage(refreshSeconds: 5),
        ),
        instrumentRepositoryProvider.overrideWithValue(repository),
        marketRepositoryProvider.overrideWithValue(marketRepository),
      ],
    );
    try {
      await body(tester);
    } finally {
      container.dispose();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    }
  });

  PagedState<PricedInstrument> listState() => container.read(list).requireValue;

  List<String> symbols() => [
    for (final item in listState().items) item.instrument.symbol,
  ];

  PriceDirection directionOf(int id) => listState().items
      .firstWhere((item) => item.instrument.id == id)
      .direction;

  /// Riverpod yeniden kurmayı sıfır süreli Timer ile yapar, süresiz `pump` onu
  /// çalıştırmaz.
  Future<void> rebuild(WidgetTester tester) => tester.pump(Duration.zero);

  void setLifecycle(WidgetTester tester, List<AppLifecycleState> states) =>
      states.forEach(tester.binding.handleAppLifecycleStateChanged);

  group('Periyodik yenileme', () {
    providerTest('FR-MOB-10 fiyat ayardaki aralıkla yenilenir', (tester) async {
      container.listen(detail, (_, _) {});
      await tester.pump();
      expect(repository.detailRequests, hasLength(1));

      repository.setPrice(thyao.id, 320);
      await tester.pump(const Duration(seconds: 4));
      expect(repository.detailRequests, hasLength(1));
      await tester.pump(const Duration(seconds: 1));
      expect(repository.detailRequests, hasLength(2));
      expect(container.read(detail).requireValue.currentPrice, 320);

      await container.read(settingsProvider.notifier).setRefreshSeconds(3);
      await rebuild(tester);
      final before = repository.detailRequests.length;
      await tester.pump(const Duration(seconds: 3));
      expect(repository.detailRequests, hasLength(before + 1));
    });

    providerTest('FR-MOB-10 piyasa durumu ve grafik 60 saniyede yenilenir', (
      tester,
    ) async {
      container
        ..listen(marketsProvider, (_, _) {})
        ..listen(pricesProvider((id: thyao.id, limit: 60)), (_, _) {});
      await tester.pump(const Duration(seconds: 59));
      expect(marketRepository.marketRequests, 1);
      expect(repository.priceRequests, hasLength(1));
      await tester.pump(const Duration(seconds: 1));
      expect(marketRepository.marketRequests, 2);
      expect(repository.priceRequests, hasLength(2));
    });

    providerTest('FR-MOB-10 ekran görünmezken istek atılmaz', (tester) async {
      final subscription = container.listen(detail, (_, _) {});
      await tester.pump();

      subscription.pause();
      await tester.pump(const Duration(minutes: 5));
      expect(repository.detailRequests, hasLength(1));

      // Dönünce beklemeden bir istek, sonra normal aralık.
      subscription.resume();
      await tester.pump();
      expect(repository.detailRequests, hasLength(2));
      await tester.pump(const Duration(seconds: 5));
      expect(repository.detailRequests, hasLength(3));
    });

    providerTest('FR-MOB-10 uygulama arkadayken istek atılmaz', (tester) async {
      container.listen(detail, (_, _) {});
      await tester.pump();

      setLifecycle(tester, [.inactive, .hidden, .paused]);
      await tester.pump(const Duration(minutes: 5));
      expect(repository.detailRequests, hasLength(1));

      setLifecycle(tester, [.hidden, .inactive, .resumed]);
      await tester.pump();
      expect(repository.detailRequests, hasLength(2));
    });

    providerTest(
      'FR-MOB-10 yenileme hatasında son fiyat kalır, sonra düzelir',
      (tester) async {
        container.listen(detail, (_, _) {});
        await tester.pump();

        repository.error = _offline;
        await tester.pump(const Duration(seconds: 5));
        final failed = container.read(detail);
        expect((failed.hasValue, failed.hasError), (true, true));
        expect(failed.requireValue.currentPrice, thyao.currentPrice);

        repository
          ..error = null
          ..setPrice(thyao.id, 321);
        await tester.pump(const Duration(seconds: 5));
        final recovered = container.read(detail);
        expect(recovered.hasError, isFalse);
        expect(recovered.requireValue.currentPrice, 321);
      },
    );

    providerTest('FR-MOB-10 cevap gecikirse ikinci istek atılmaz', (
      tester,
    ) async {
      container.listen(detail, (_, _) {});
      await tester.pump();

      final gate = repository.gate = Completer<void>();
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 5));
      expect(repository.detailRequests, hasLength(2));

      gate.complete();
      repository.gate = null;
      await tester.pump(const Duration(seconds: 5));
      expect(repository.detailRequests, hasLength(3));
    });

    providerTest('FR-MOB-10 ilk yükleme hata aldıysa kendiliğinden denenmez', (
      tester,
    ) async {
      repository.error = _offline;
      container.listen(detail, (_, _) {});
      await tester.pump();
      expect(container.read(detail).hasValue, isFalse);

      repository.error = null;
      await tester.pump(const Duration(minutes: 1));
      expect(repository.detailRequests, hasLength(1));

      container.invalidate(detail);
      await rebuild(tester);
      expect(container.read(detail).requireValue.symbol, 'THYAO');
      await tester.pump(const Duration(seconds: 5));
      expect(repository.detailRequests, hasLength(3));
    });

    providerTest('FR-MOB-10 404 alan yenileme durur', (tester) async {
      container.listen(detail, (_, _) {});
      await tester.pump();

      repository.error = _notFound;
      await tester.pump(const Duration(seconds: 5));
      expect(container.read(detail).error, _notFound);
      await tester.pump(const Duration(minutes: 1));
      expect(repository.detailRequests, hasLength(2));
    });
  });

  group('Sayfalı liste', () {
    Future<void> openMany(WidgetTester tester, int count) async {
      repository.instruments = manyInstruments(count);
      container.listen(list, (_, _) {});
      await tester.pump();
    }

    Future<void> loadMore(WidgetTester tester) async {
      container.read(list.notifier).loadMore();
      await tester.pump();
    }

    providerTest('FR-MOB-14 sonraki sayfa listeye eklenir, sonda durur', (
      tester,
    ) async {
      await openMany(tester, 45);
      expect((symbols().length, listState().hasMore), (20, true));
      await loadMore(tester);
      await loadMore(tester);
      expect((symbols().length, listState().hasMore), (45, false));
      expect(symbols().toSet(), hasLength(45));
      expect([for (final r in repository.listRequests) r.page], [0, 1, 2]);

      await loadMore(tester);
      expect(repository.listRequests, hasLength(3));
    });

    providerTest('FR-MOB-14 araya varlık girince satır tekrar etmez', (
      tester,
    ) async {
      await openMany(tester, 45);
      repository.instruments = [
        instrument(900, 'AAA'),
        ...repository.instruments,
      ];
      await loadMore(tester);
      expect(symbols(), hasLength(39));
      expect(symbols().toSet(), hasLength(39));

      // Sıradaki sayfa satır sayısından değil, yüklenen sayfadan bulunur.
      await loadMore(tester);
      expect(repository.listRequests.last.page, 2);
      expect(listState().hasMore, isFalse);
    });

    providerTest('FR-MOB-14 aşağı çekince bekleyen sayfa yeni listeye girmez', (
      tester,
    ) async {
      await openMany(tester, 45);
      final gate = repository.gate = Completer<void>();
      await loadMore(tester);
      expect(listState().isLoadingMore, isTrue);

      // Eski cevap atılır, yeni listenin aynı sayfası yeniden istenir.
      repository.gate = null;
      await container.read(list.notifier).reload();
      await tester.pump();
      expect([for (final r in repository.listRequests) r.page], [0, 1, 0, 1]);
      final fresh = listState();
      expect((fresh.items.length, fresh.pages), (40, 2));
      gate.complete();
      await tester.pump();
      expect(listState(), same(fresh));
    });

    providerTest('FR-MOB-14 sayfa hatası yenilemede kalır, kendiliğinden '
        'denenmez', (tester) async {
      await openMany(tester, 45);
      repository.error = _offline;
      await loadMore(tester);
      expect(listState().moreError, _offline);
      expect(symbols(), hasLength(20));

      repository.error = null;
      await tester.pump(const Duration(seconds: 5));
      expect(listState().moreError, _offline);
      expect([for (final r in repository.listRequests) r.page], [0, 1, 0]);

      await loadMore(tester);
      expect(listState().moreError, isNull);
      expect(symbols(), hasLength(40));
    });

    providerTest('FR-MOB-10 yüklü satırlar tek istekle, en fazla 100 satır '
        'yenilenir', (tester) async {
      await openMany(tester, 130);
      await loadMore(tester);
      await tester.pump(const Duration(seconds: 5));
      expect(repository.listRequests.last, (
        filter: const InstrumentFilter(),
        page: 0,
        size: 40,
      ));

      for (var page = 2; page < 7; page++) {
        await loadMore(tester);
      }
      expect(symbols(), hasLength(130));
      repository
        ..setPrice(0, 500)
        ..setPrice(120, 500);
      await tester.pump(const Duration(seconds: 5));
      expect(repository.listRequests.last.size, 100);
      expect(symbols(), hasLength(130));
      expect(listState().hasMore, isFalse);
      expect(directionOf(0), PriceDirection.up);
      expect(directionOf(120), PriceDirection.none);
    });
  });

  group('Fiyatın yönü', () {
    providerTest('FR-MOB-15 yön son yenilemeye göredir, ilk yüklemede yoktur', (
      tester,
    ) async {
      container.listen(list, (_, _) {});
      await tester.pump();
      expect(
        {for (final item in listState().items) item.direction},
        {PriceDirection.none},
      );

      repository
        ..setPrice(1, 319)
        ..setPrice(2, 58);
      await tester.pump(const Duration(seconds: 5));
      expect(directionOf(1), PriceDirection.up);
      expect(directionOf(2), PriceDirection.down);
      expect(directionOf(3), PriceDirection.none);

      // Fiyat değişmeyen sonraki yenilemede ok kalkar.
      await tester.pump(const Duration(seconds: 5));
      expect(directionOf(1), PriceDirection.none);
    });

    providerTest('FR-MOB-15 elle yenilemede yön yazılmaz', (tester) async {
      container.listen(list, (_, _) {});
      await tester.pump();
      repository.setPrice(1, 330);
      await container.read(list.notifier).reload();
      expect(listState().items, hasLength(instruments.length));
      expect(directionOf(1), PriceDirection.none);
    });
  });
}
