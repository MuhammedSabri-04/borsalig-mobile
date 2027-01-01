// P13 – Piyasa yönetimi modellerinin testleri
import 'package:borsalig_mobile/models/announcement_request.dart';
import 'package:borsalig_mobile/models/instrument_filter.dart';
import 'package:borsalig_mobile/models/instrument_request.dart';
import 'package:borsalig_mobile/models/market_event.dart';
import 'package:borsalig_mobile/models/simulator_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('FR-MKT-10 ekleme isteğinin gövdesi beş alandır', () {
    const request = InstrumentCreateRequest(
      marketId: 1,
      sectorId: 2,
      symbol: 'DENEME1',
      name: 'Deneme varlığı',
      initialPrice: 12.5,
    );
    expect(request.toJson(), {
      'marketId': 1,
      'sectorId': 2,
      'symbol': 'DENEME1',
      'name': 'Deneme varlığı',
      'initialPrice': 12.5,
    });
  });

  test('FR-MKT-11 düzenlemede üç alan birlikte gider', () {
    for (final active in [true, false]) {
      final request = InstrumentUpdateRequest(
        name: 'Akbank',
        sectorId: 2,
        active: active,
      );
      expect(request.toJson(), {
        'name': 'Akbank',
        'sectorId': 2,
        'active': active,
      });
    }
  });

  test('FR-SIM-08 olayın hedefi koduyla, düşüş eksi yüzdeyle gider', () {
    const onSector = MarketEventRequest(
      target: MarketEventTarget.sector,
      targetId: 2,
      percent: -5,
    );
    expect(onSector.toJson(), {
      'targetType': 'SECTOR',
      'targetId': 2,
      'percent': -5.0,
    });
    const onMarket = MarketEventRequest(
      target: MarketEventTarget.market,
      targetId: 1,
      percent: 2.5,
    );
    expect(onMarket.toJson(), {
      'targetType': 'MARKET',
      'targetId': 1,
      'percent': 2.5,
    });
  });

  test('FR-SIM-10 simülatörün durumu ve aralığı okunur', () {
    final status = SimulatorStatus.fromJson(const {
      'running': false,
      'intervalSeconds': 5,
      'yeniAlan': 'x',
    });
    expect(status.isRunning, isFalse);
    expect(status.intervalSeconds, 5);
  });

  test('FR-ANN-02 duyuru metninin satır sonları gövdede durur', () {
    const request = AnnouncementRequest(
      title: 'Bakım',
      body: 'İlk satır\n\nSon satır 🚀',
    );
    expect(request.toJson(), {
      'title': 'Bakım',
      'body': 'İlk satır\n\nSon satır 🚀',
    });
  });

  group('FR-MKT-11 pasif varlıkları isteyen süzgeç', () {
    const filter = InstrumentFilter(includeInactive: true);

    test('FR-MKT-11 istemeyenle eşit değildir', () {
      expect(const InstrumentFilter().includeInactive, isFalse);
      expect(filter == const InstrumentFilter(), isFalse);
      // `const` iki nesneyi aynı nesne yapardı, eşitlik denenmezdi.
      // ignore: prefer_const_constructors
      final same = InstrumentFilter(includeInactive: true);
      expect(filter == same, isTrue);
      expect(filter.hashCode, same.hashCode);
    });

    test('FR-MKT-11 piyasa, sektör ve arama seçilince değeri korunur', () {
      final changed = filter.withMarket('BIST').withSector(2).withQuery('ak');
      expect(changed.includeInactive, isTrue);
      expect(
        changed,
        const InstrumentFilter(
          marketCode: 'BIST',
          sectorId: 2,
          query: 'ak',
          includeInactive: true,
        ),
      );
      expect(
        const InstrumentFilter().withMarket('BIST').includeInactive,
        isFalse,
      );
    });
  });
}
