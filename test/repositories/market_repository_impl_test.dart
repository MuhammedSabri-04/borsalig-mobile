// P05 – Piyasa ve varlık repository testleri, P13 – varlık yazma istekleri
import 'package:borsalig_mobile/models/instrument_filter.dart';
import 'package:borsalig_mobile/models/instrument_request.dart';
import 'package:borsalig_mobile/repositories/impl/instrument_repository_impl.dart';
import 'package:borsalig_mobile/repositories/impl/market_repository_impl.dart';
import 'package:borsalig_mobile/services/api_client.dart';
import 'package:borsalig_mobile/services/token_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_http_adapter.dart';

void main() {
  const thyao = {
    'id': 1,
    'symbol': 'THYAO',
    'name': 'Türk Hava Yolları',
    'marketCode': 'BIST',
    'sectorId': 4,
    'sectorName': 'Havacılık',
    'currentPrice': 318.4,
    'active': true,
  };

  late FakeHttpAdapter http;
  late ApiClient api;

  setUp(() {
    http = FakeHttpAdapter(
      (request) => okAnswer(switch (request.path) {
        '/markets' => [
          {
            'id': 1,
            'code': 'BIST',
            'name': 'Borsa İstanbul',
            'currency': 'TRY',
            'openTime': '10:00:00',
            'closeTime': '18:00:00',
            'commissionRate': 0.002,
            'weekendOpen': false,
            'active': true,
            'open': false,
          },
        ],
        '/sectors' => [
          {'id': 4, 'name': 'Havacılık'},
        ],
        '/instruments' => {
          'content': [thyao],
          'page': 1,
          'size': 20,
          'totalElements': 41,
          'totalPages': 3,
        },
        '/instruments/1/prices' => [
          {'price': 311.79, 'recordedAt': '2026-12-24T14:11:00'},
          {'price': 318.4, 'recordedAt': '2026-12-24T14:12:00'},
        ],
        _ => thyao,
      }),
    );
    api = ApiClient(
      baseUrl: 'https://example.com/api/v1',
      tokenStorage: TokenStorage(),
      httpAdapter: http,
    );
  });

  test('FR-MKT-01 piyasalar ve durumları okunur', () async {
    final markets = await MarketRepositoryImpl(api).getMarkets();
    expect(http.requests.single.path, '/markets');
    expect(markets.single.stateLabel, 'Kapalı');
  });

  test('FR-MKT-03 sektörler okunur', () async {
    final sectors = await MarketRepositoryImpl(api).getSectors();
    expect(http.requests.single.path, '/sectors');
    expect(sectors.single.name, 'Havacılık');
  });

  test('FR-MKT-02 boş süzgeç alanı gönderilmez', () async {
    final result = await InstrumentRepositoryImpl(api)
        .getInstruments(const InstrumentFilter(), page: 0, size: 20);
    expect(http.requests.single.path, '/instruments');
    expect(http.requests.single.queryParameters, {'page': 0, 'size': 20});
    expect(result.content.single.symbol, 'THYAO');
    expect(result.hasMore, isTrue);
  });

  test('FR-MKT-03 arama, piyasa ve sektör birlikte gönderilir', () async {
    await InstrumentRepositoryImpl(api).getInstruments(
      const InstrumentFilter(marketCode: 'BIST', sectorId: 4, query: 'tür'),
      page: 2,
      size: 20,
    );
    expect(http.requests.single.queryParameters, {
      'market': 'BIST',
      'sector': 4,
      'q': 'tür',
      'page': 2,
      'size': 20,
    });
  });

  test('FR-MKT-04 varlık numarasıyla okunur', () async {
    final instrument = await InstrumentRepositoryImpl(api).getInstrument(1);
    expect(http.requests.single.path, '/instruments/1');
    expect(instrument.currentPrice, 318.4);
  });

  test('FR-MKT-05 fiyat geçmişi istenen kayıt sayısıyla okunur', () async {
    final prices = await InstrumentRepositoryImpl(api).getPrices(1, limit: 240);
    expect(http.requests.single.path, '/instruments/1/prices');
    expect(http.requests.single.queryParameters, {'limit': 240});
    expect([for (final point in prices) point.price], [311.79, 318.4]);
  });

  test('FR-MKT-11 pasif varlıklar sadece yönetim listesinde istenir', () async {
    final repository = InstrumentRepositoryImpl(api);
    await repository.getInstruments(
      const InstrumentFilter(includeInactive: true),
      page: 0,
      size: 20,
    );
    await repository.getInstruments(
      const InstrumentFilter(),
      page: 0,
      size: 20,
    );
    final [managed, listed] = http.requests;
    expect(managed.queryParameters, {
      'includeInactive': true,
      'page': 0,
      'size': 20,
    });
    expect(listed.queryParameters, {'page': 0, 'size': 20});
  });

  test('FR-MKT-10 varlık ekleme isteği ve dönen varlık', () async {
    final created = await InstrumentRepositoryImpl(api).createInstrument(
      const InstrumentCreateRequest(
        marketId: 1,
        sectorId: 4,
        symbol: 'THYAO',
        name: 'Türk Hava Yolları',
        initialPrice: 318.4,
      ),
    );
    expect(created.symbol, 'THYAO');
    final request = http.requests.single;
    expect((request.method, request.path), ('POST', '/admin/instruments'));
    expect(request.data, {
      'marketId': 1,
      'sectorId': 4,
      'symbol': 'THYAO',
      'name': 'Türk Hava Yolları',
      'initialPrice': 318.4,
    });
  });

  test('FR-MKT-11 varlık düzenleme isteği numarasıyla gider', () async {
    final updated = await InstrumentRepositoryImpl(api).updateInstrument(
      1,
      const InstrumentUpdateRequest(
        name: 'Türk Hava Yolları',
        sectorId: 4,
        active: false,
      ),
    );
    expect(updated.id, 1);
    final request = http.requests.single;
    expect((request.method, request.path), ('PUT', '/admin/instruments/1'));
    expect(request.data, {
      'name': 'Türk Hava Yolları',
      'sectorId': 4,
      'active': false,
    });
  });

  test('FR-MKT-12 varlık silme gövdesizdir', () async {
    await InstrumentRepositoryImpl(api).deleteInstrument(1);
    final request = http.requests.single;
    expect((request.method, request.path), ('DELETE', '/admin/instruments/1'));
    expect(request.data, isNull);
  });
}
