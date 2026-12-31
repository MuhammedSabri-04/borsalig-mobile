// P09 – Bildirim modeli testleri
import 'package:borsalig_mobile/models/app_notification.dart';
import 'package:flutter_test/flutter_test.dart';

/// 09 bölüm 5.11'deki örnek.
const _json = <String, dynamic>{
  'id': 88,
  'type': 'PRICE_ALERT',
  'title': 'Fiyat alarmı: BTC',
  'body': 'BTC 96.000,00 TL hedefinize ulaştı. Şu anki fiyat: 96.420,00 TL',
  'read': false,
  'createdAt': '2026-12-24T14:12:00',
};

void main() {
  test('FR-NTF-01 bildirim çözülür, zaman dönüştürülmez', () {
    final item = AppNotification.fromJson(_json);
    expect((item.id, item.isRead), (88, false));
    expect(item.title, 'Fiyat alarmı: BTC');
    expect(item.body, _json['body']);
    expect(item.createdAt, DateTime(2026, 12, 24, 14, 12));
    expect(AppNotification.fromJson({..._json, 'read': true}).isRead, isTrue);
  });

  test('FR-NTF-05 alarm ve lig bitişi türleri etiketlidir', () {
    for (final (code, type, label) in [
      ('PRICE_ALERT', NotificationType.priceAlert, 'Fiyat alarmı'),
      ('LEAGUE_FINISHED', NotificationType.leagueFinished, 'Lig bitti'),
    ]) {
      final item = AppNotification.fromJson({..._json, 'type': code});
      expect((item.type, item.typeLabel), (type, label));
    }
  });

  test('FR-NTF-06 emir türleri etiketlidir', () {
    for (final (code, type, label) in [
      ('ORDER_FILLED', NotificationType.orderFilled, 'Emir gerçekleşti'),
      ('ORDER_REJECTED', NotificationType.orderRejected, 'Emir reddedildi'),
    ]) {
      final item = AppNotification.fromJson({..._json, 'type': code});
      expect((item.type, item.typeLabel), (type, label));
    }
  });

  test('NFR-API-03 bilinmeyen tür ve alan sorun olmaz', () {
    final item = AppNotification.fromJson({
      ..._json,
      'type': 'SEASON_STARTED',
      'yeni': 1,
    });
    expect(item.type, isNull);
    expect(item.typeLabel, 'SEASON_STARTED');
  });
}
