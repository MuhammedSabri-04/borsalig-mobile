// P08 – İzleme listesi ve alarm repository testleri
import 'dart:convert';

import 'package:borsalig_mobile/models/alert_request.dart';
import 'package:borsalig_mobile/models/price_alert.dart';
import 'package:borsalig_mobile/repositories/impl/alert_repository_impl.dart';
import 'package:borsalig_mobile/repositories/impl/watchlist_repository_impl.dart';
import 'package:borsalig_mobile/services/api_client.dart';
import 'package:borsalig_mobile/services/token_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_http_adapter.dart';

const _watchlist = {
  'id': 5,
  'name': 'Favoriler',
  'items': [
    {
      'instrumentId': 1,
      'symbol': 'THYAO',
      'name': 'Türk Hava Yolları',
      'currentPrice': 318.4000,
      'active': true,
    },
  ],
};

const _alert = {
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
  late FakeHttpAdapter http;
  late WatchlistRepositoryImpl watchlists;
  late AlertRepositoryImpl alerts;

  void answerWith(Object? data) {
    http = FakeHttpAdapter((_) => okAnswer(data));
    final api = ApiClient(
      baseUrl: 'https://example.com/api/v1',
      tokenStorage: TokenStorage(),
      httpAdapter: http,
    );
    watchlists = WatchlistRepositoryImpl(api);
    alerts = AlertRepositoryImpl(api);
  }

  /// Tek isteğin metodu, yolu ve gönderilen gövdesi.
  (String, String, String?) sent() {
    final request = http.requests.single;
    return (
      request.method,
      request.path,
      request.data == null ? null : jsonEncode(request.data),
    );
  }

  test('FR-WCH-02 listeler sayfasız okunur', () async {
    answerWith([_watchlist]);
    final lists = await watchlists.getWatchlists();
    expect(lists.single.items.single.symbol, 'THYAO');
    expect(sent(), ('GET', '/watchlists', null));
    expect(http.requests.single.queryParameters, isEmpty);
  });

  test('FR-WCH-01 liste adıyla oluşturulur', () async {
    answerWith(_watchlist);
    expect((await watchlists.createWatchlist('Favoriler')).id, 5);
    expect(sent(), ('POST', '/watchlists', '{"name":"Favoriler"}'));
  });

  test('FR-WCH-03 listenin adı değişir', () async {
    answerWith(_watchlist);
    await watchlists.renameWatchlist(5, 'Uzun vade');
    expect(sent(), ('PUT', '/watchlists/5', '{"name":"Uzun vade"}'));
  });

  test('FR-WCH-04 liste silinir', () async {
    answerWith(null);
    await watchlists.deleteWatchlist(5);
    expect(sent(), ('DELETE', '/watchlists/5', null));
  });

  test('FR-WCH-05 varlık listeye eklenir', () async {
    answerWith(_watchlist);
    expect((await watchlists.addItem(5, 1)).contains(1), isTrue);
    expect(sent(), ('POST', '/watchlists/5/items', '{"instrumentId":1}'));
  });

  test('FR-WCH-06 varlık listeden çıkarılır', () async {
    answerWith(null);
    await watchlists.removeItem(5, 1);
    expect(sent(), ('DELETE', '/watchlists/5/items/1', null));
  });

  test('FR-ALR-06 alarmlar sayfa sayfa okunur', () async {
    answerWith({
      'content': [_alert],
      'page': 1,
      'size': 20,
      'totalElements': 41,
      'totalPages': 3,
    });
    final page = await alerts.getAlerts(page: 1, size: 20);
    expect(page.content.single.symbol, 'THYAO');
    expect(page.hasMore, isTrue);
    expect(sent(), ('GET', '/alerts', null));
    expect(http.requests.single.queryParameters, {'page': 1, 'size': 20});
  });

  test('FR-ALR-01 alarm koşulu ve hedefiyle kurulur', () async {
    for (final (condition, target, body) in [
      (
        AlertCondition.above,
        318.4,
        '{"instrumentId":1,"condition":"ABOVE","targetPrice":318.4}',
      ),
      // En küçük ve en büyük değer üslü yazılmaz, haneleri bozulmaz.
      (
        AlertCondition.below,
        0.0001,
        '{"instrumentId":1,"condition":"BELOW","targetPrice":0.0001}',
      ),
      (
        AlertCondition.above,
        9999999999.9999,
        '{"instrumentId":1,"condition":"ABOVE",'
            '"targetPrice":9999999999.9999}',
      ),
    ]) {
      answerWith(_alert);
      final created = await alerts.createAlert(
        AlertRequest(
          instrumentId: 1,
          condition: condition,
          targetPrice: target,
        ),
      );
      expect(created.id, 14);
      expect(sent(), ('POST', '/alerts', body));
    }
  });

  test('FR-ALR-07 alarm silinir', () async {
    answerWith(null);
    await alerts.deleteAlert(14);
    expect(sent(), ('DELETE', '/alerts/14', null));
  });
}
