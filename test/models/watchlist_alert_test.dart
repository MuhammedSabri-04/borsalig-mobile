// P08 – İzleme listesi ve alarm modeli testleri
import 'package:borsalig_mobile/models/price_alert.dart';
import 'package:borsalig_mobile/models/watchlist.dart';
import 'package:flutter_test/flutter_test.dart';

/// 09 bölüm 5.10'daki örnek.
const _alert = <String, dynamic>{
  'id': 14,
  'instrumentId': 1,
  'symbol': 'THYAO',
  'name': 'Türk Hava Yolları',
  'condition': 'ABOVE',
  'targetPrice': 325.0000,
  'active': true,
  'createdAt': '2026-12-24T13:48:00',
  'triggeredAt': null,
};

void main() {
  test('FR-WCH-02 liste ve varlıkları çözülür, bilinmeyen alan sorun '
      'olmaz', () {
    final list = Watchlist.fromJson(const {
      'id': 5,
      'name': 'Favoriler',
      'yeni': 1,
      'items': [
        {
          'instrumentId': 1,
          'symbol': 'THYAO',
          'name': 'Türk Hava Yolları',
          // Tam sayı gelen fiyat da okunur.
          'currentPrice': 318,
          'active': false,
        },
      ],
    });
    expect((list.id, list.name), (5, 'Favoriler'));
    final item = list.items.single;
    expect((item.instrumentId, item.symbol), (1, 'THYAO'));
    expect((item.name, item.currentPrice), ('Türk Hava Yolları', 318.0));
    expect(item.active, isFalse);
    expect(list.contains(1), isTrue);
    expect(list.contains(2), isFalse);
  });

  test('FR-ALR-06 kurulu alarm çözülür', () {
    final alert = PriceAlert.fromJson(_alert);
    expect((alert.id, alert.instrumentId), (14, 1));
    expect((alert.symbol, alert.name), ('THYAO', 'Türk Hava Yolları'));
    expect(alert.conditionLabel, 'Fiyat üstüne çıkınca');
    expect(alert.targetPrice, 325.0);
    expect(alert.statusLabel, 'Aktif');
    expect(alert.createdAt, DateTime(2026, 12, 24, 13, 48));
    expect(alert.triggeredAt, isNull);
  });

  test('FR-ALR-03 tetiklenen alarmın durumu ve zamanı', () {
    final alert = PriceAlert.fromJson({
      ..._alert,
      'condition': 'BELOW',
      'active': false,
      'triggeredAt': '2026-12-24T14:12:00',
    });
    expect(alert.conditionLabel, 'Fiyat altına inince');
    expect(alert.statusLabel, 'Tetiklendi');
    expect(alert.triggeredAt, DateTime(2026, 12, 24, 14, 12));
  });

  test('NFR-API-03 bilinmeyen alarm koşulu kod olarak yazılır', () {
    final alert = PriceAlert.fromJson({..._alert, 'condition': 'CROSS'});
    expect(alert.conditionLabel, 'CROSS');
  });
}
