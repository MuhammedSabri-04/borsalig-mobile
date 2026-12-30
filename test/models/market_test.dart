// P05 – Piyasa ve varlık modeli testleri
import 'package:borsalig_mobile/models/instrument.dart';
import 'package:borsalig_mobile/models/instrument_filter.dart';
import 'package:borsalig_mobile/models/market.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/models/price_point.dart';
import 'package:borsalig_mobile/models/priced_instrument.dart';
import 'package:borsalig_mobile/models/sector.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_market_data.dart';

void main() {
  test('NFR-API-03 bilinmeyen alan modelleri bozmaz', () {
    final market = Market.fromJson({
      'id': 1,
      'code': 'BIST',
      'name': 'Borsa İstanbul',
      'currency': 'TRY',
      'openTime': '10:00:00',
      'closeTime': '18:00:00',
      'commissionRate': 0.0020,
      'weekendOpen': false,
      'active': true,
      'open': true,
      'yeniAlan': 1,
    });
    expect(market.code, 'BIST');
    expect(market.isOpen, isTrue);
    expect(market.commissionRate, 0.002);

    final instrument = Instrument.fromJson({
      'id': 1,
      'symbol': 'THYAO',
      'name': 'Türk Hava Yolları',
      'marketCode': 'BIST',
      'sectorId': 4,
      'sectorName': 'Havacılık',
      'currentPrice': 318,
      'active': true,
      'yeniAlan': null,
    });
    // Tam sayı gelen fiyat da okunur.
    expect(instrument.currentPrice, 318.0);

    final sector = Sector.fromJson({'id': 4, 'name': 'Havacılık', 'x': 1});
    expect(sector.name, 'Havacılık');
  });

  test('NFR-API-08 kayıt zamanı dönüştürülmez', () {
    final point = PricePoint.fromJson({
      'price': 318.4,
      'recordedAt': '2026-12-24T14:12:00',
    });
    expect((point.recordedAt.hour, point.recordedAt.minute), (14, 12));
  });

  test('FR-MKT-01 işlem saatleri dört biçimde yazılır', () {
    String hours(String open, String close, {required bool weekend}) => market(
      'X',
      openTime: open,
      closeTime: close,
      weekendOpen: weekend,
    ).hoursLabel;

    expect(hours('10:00:00', '18:00:00', weekend: true), '10:00–18:00');
    expect(
      hours('10:00:00', '18:00:00', weekend: false),
      '10:00–18:00, hafta sonu kapalı',
    );
    expect(hours('00:00:00', '00:00:00', weekend: true), 'Gün boyu açık');
    expect(
      hours('00:00:00', '00:00:00', weekend: false),
      'Gün boyu açık, hafta sonu kapalı',
    );
  });

  test('FR-SIM-01 piyasanın durumu backend\'in cevabından yazılır', () {
    expect(market('X').stateLabel, 'Açık');
    expect(market('X', isOpen: false).stateLabel, 'Kapalı');
    expect(market('X', active: false).stateLabel, 'Pasif');
  });

  test('FR-MOB-14 son sayfadan sonra sayfa yoktur', () {
    PageResult<int> page(int page, int totalPages) => PageResult.fromJson({
      'content': [
        {'id': 1},
      ],
      'page': page,
      'size': 20,
      'totalPages': totalPages,
    }, (json) => json['id'] as int);

    expect(page(0, 2).hasMore, isTrue);
    expect(page(1, 2).hasMore, isFalse);
    // Boş listede toplam sayfa 0 gelir.
    expect(page(0, 0).hasMore, isFalse);
  });

  test('FR-MKT-03 aynı içerikli iki süzgeç eşittir', () {
    const filter = InstrumentFilter(marketCode: 'BIST', query: 'tür');
    expect(
      const InstrumentFilter().withMarket('BIST').withQuery('tür'),
      filter,
    );
    expect(filter.withSector(4), isNot(filter));
    expect(filter.withSector(4).withSector(null).hashCode, filter.hashCode);
  });

  test('FR-MOB-15 yön iki değerin karşılaştırmasıdır', () {
    expect(PriceDirection.between(10, 10.01), PriceDirection.up);
    expect(PriceDirection.between(10, 9.99), PriceDirection.down);
    expect(PriceDirection.between(10, 10), PriceDirection.none);
    expect(PriceDirection.between(null, 10), PriceDirection.none);
  });
}
