// P09 – Bildirim repository testleri, P09B – silme
import 'package:borsalig_mobile/repositories/impl/notification_repository_impl.dart';
import 'package:borsalig_mobile/services/api_client.dart';
import 'package:borsalig_mobile/services/token_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_http_adapter.dart';

const _notification = {
  'id': 88,
  'type': 'PRICE_ALERT',
  'title': 'Fiyat alarmı: BTC',
  'body': 'BTC 96.000,00 TL hedefinize ulaştı. Şu anki fiyat: 96.420,00 TL',
  'read': true,
  'createdAt': '2026-12-24T14:12:00',
};

void main() {
  late FakeHttpAdapter http;
  late NotificationRepositoryImpl repository;

  void answerWith(Object? data) {
    http = FakeHttpAdapter((_) => okAnswer(data));
    repository = NotificationRepositoryImpl(
      ApiClient(
        baseUrl: 'https://example.com/api/v1',
        tokenStorage: TokenStorage(),
        httpAdapter: http,
      ),
    );
  }

  /// Tek isteğin metodu, yolu ve gövdesi.
  (String, String, Object?) sent() {
    final request = http.requests.single;
    return (request.method, request.path, request.data);
  }

  test('FR-NTF-01 bildirimler sayfasıyla istenir', () async {
    answerWith({
      'content': [_notification],
      'page': 1,
      'size': 20,
      'totalElements': 21,
      'totalPages': 2,
    });
    final result = await repository.getNotifications(page: 1, size: 20);
    expect(result.content.single.id, 88);
    expect(result.hasMore, isFalse);
    expect(sent(), ('GET', '/notifications', null));
    expect(http.requests.single.queryParameters, {'page': 1, 'size': 20});
  });

  test('FR-NTF-02 okundu yapma gövdesizdir, bildirimin son hâlini '
      'döner', () async {
    answerWith(_notification);
    final item = await repository.markRead(88);
    expect((item.id, item.isRead), (88, true));
    expect(sent(), ('PUT', '/notifications/88/read', null));
  });

  test('FR-NTF-03 tümünü okundu yapma cevabı boştur', () async {
    answerWith(null);
    await repository.markAllRead();
    expect(sent(), ('PUT', '/notifications/read-all', null));
  });

  test('FR-NTF-04 okunmamış sayısı `count` alanıdır', () async {
    answerWith({'count': 3});
    expect(await repository.getUnreadCount(), 3);
    expect(sent(), ('GET', '/notifications/unread-count', null));
  });

  test('FR-NTF-07 silme gövdesizdir, cevabı boştur', () async {
    answerWith(null);
    await repository.delete(88);
    expect(sent(), ('DELETE', '/notifications/88', null));
  });

  test('FR-NTF-08 okunmuşlar tek istekle silinir, cevabı boştur', () async {
    answerWith(null);
    await repository.deleteRead();
    expect(sent(), ('DELETE', '/notifications/read', null));
  });
}
