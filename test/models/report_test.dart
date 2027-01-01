// P10 – Rapor modeli testleri
import 'package:borsalig_mobile/models/report.dart';
import 'package:flutter_test/flutter_test.dart';

/// 09 bölüm 5.13'teki örnek.
const _json = <String, dynamic>{
  'userCount': 47,
  'activeLeagueCount': 9,
  'todayTradeCount': 164,
  'todayVolume': 412680.00,
  'topInstruments': [
    {'symbol': 'THYAO', 'tradeCount': 38},
  ],
  'volumeByMarket': [
    {'marketCode': 'BIST', 'volume': 412680.00},
  ],
};

void main() {
  test('FR-RPT-01 raporun bütün alanları çözülür', () {
    final report = Report.fromJson(_json);
    expect((report.activeUserCount, report.activeLeagueCount), (47, 9));
    expect((report.todayTradeCount, report.todayVolume), (164, 412680.0));
    final top = report.topInstruments.single;
    expect((top.symbol, top.tradeCount), ('THYAO', 38));
    final market = report.volumeByMarket.single;
    expect((market.marketCode, market.volume), ('BIST', 412680.0));
  });

  test('FR-RPT-01 işlem olmayan günde sayılar sıfır, listeler boştur', () {
    final report = Report.fromJson({
      ..._json,
      'todayTradeCount': 0,
      // Kesirsiz sayı JSON'da tam sayı gelir.
      'todayVolume': 0,
      'topInstruments': <Object>[],
      'volumeByMarket': <Object>[],
    });
    expect((report.todayTradeCount, report.todayVolume), (0, 0.0));
    expect(report.topInstruments, isEmpty);
    expect(report.volumeByMarket, isEmpty);
  });

  test('NFR-API-03 bilinmeyen alan ve piyasa sorun olmaz', () {
    final report = Report.fromJson({
      ..._json,
      'yeni': 1,
      'volumeByMarket': [
        {'marketCode': 'VIOP', 'volume': 5.5, 'yeni': 1},
      ],
    });
    expect(report.volumeByMarket.single.marketCode, 'VIOP');
  });
}
