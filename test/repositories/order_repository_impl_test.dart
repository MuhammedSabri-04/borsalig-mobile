// P06 – Emir ve portföy repository testleri
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/models/order_request.dart';
import 'package:borsalig_mobile/repositories/impl/order_repository_impl.dart';
import 'package:borsalig_mobile/repositories/impl/portfolio_repository_impl.dart';
import 'package:borsalig_mobile/services/api_client.dart';
import 'package:borsalig_mobile/services/token_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_http_adapter.dart';

const _order = {
  'id': 501,
  'portfolioId': 20,
  'instrumentId': 1,
  'symbol': 'THYAO',
  'side': 'BUY',
  'type': 'MARKET',
  'quantity': 10,
  'status': 'CANCELLED',
  'createdAt': '2026-12-24T14:31:00',
  'price': null,
  'commission': null,
  'executedAt': null,
  'rejectReason': null,
  'reservedAmount': null,
  'reservedQuantity': null,
};

const _trade = {
  'id': 410,
  'orderId': 501,
  'instrumentId': 1,
  'symbol': 'THYAO',
  'side': 'BUY',
  'quantity': 10,
  'price': 318.4,
  'commission': 6.37,
  'executedAt': '2026-12-24T14:31:00',
};

Map<String, dynamic> _page(Object item) => {
  'content': [item],
  'page': 0,
  'size': 20,
  'totalElements': 21,
  'totalPages': 2,
};

void main() {
  late FakeHttpAdapter http;
  late OrderRepositoryImpl orders;
  late PortfolioRepositoryImpl portfolios;

  void answerWith(Object Function(String method, String path) answer) {
    http = FakeHttpAdapter(
      (request) => okAnswer(answer(request.method, request.path)),
    );
    final api = ApiClient(
      baseUrl: 'https://example.com/api/v1',
      tokenStorage: TokenStorage(),
      httpAdapter: http,
    );
    orders = OrderRepositoryImpl(api);
    portfolios = PortfolioRepositoryImpl(api);
  }

  test('FR-TRD-09 emir gövdesinde tip her zaman MARKET gider', () async {
    answerWith((_, _) => _order);
    final order = await orders.createOrder(
      const OrderRequest(
        portfolioId: 20,
        instrumentId: 1,
        side: OrderSide.buy,
        quantity: 10,
      ),
    );
    final request = http.requests.single;
    expect((request.method, request.path), ('POST', '/orders'));
    expect(request.data, {
      'portfolioId': 20,
      'instrumentId': 1,
      'side': 'BUY',
      'type': 'MARKET',
      'quantity': 10,
    });
    expect(order.id, 501);
  });

  test('FR-TRD-01 ret nedeni 422 cevabından okunur', () async {
    http = FakeHttpAdapter((_) => errorAnswer(422, '1300', 'Yetersiz bakiye'));
    orders = OrderRepositoryImpl(
      ApiClient(
        baseUrl: 'https://example.com/api/v1',
        tokenStorage: TokenStorage(),
        httpAdapter: http,
      ),
    );
    await expectLater(
      orders.createOrder(
        const OrderRequest(
          portfolioId: 20,
          instrumentId: 1,
          side: OrderSide.buy,
          quantity: 1000000,
        ),
      ),
      throwsA(
        isA<ApiException>()
            .having((e) => e.status, 'status', 422)
            .having((e) => e.message, 'message', 'Yetersiz bakiye'),
      ),
    );
    expect(http.requests, hasLength(1));
  });

  test('FR-TRD-18 durum sadece seçiliyken gönderilir', () async {
    answerWith((_, _) => _page(_order));
    final all = await orders.getOrders(
      portfolioId: 20,
      status: null,
      page: 0,
      size: 20,
    );
    expect(http.requests.last.path, '/orders');
    expect(http.requests.last.queryParameters, {
      'portfolioId': 20,
      'page': 0,
      'size': 20,
    });
    expect(all.content.single.symbol, 'THYAO');
    expect(all.hasMore, isTrue);

    await orders.getOrders(
      portfolioId: 20,
      status: OrderStatus.pending,
      page: 1,
      size: 20,
    );
    expect(http.requests.last.queryParameters, {
      'portfolioId': 20,
      'status': 'PENDING',
      'page': 1,
      'size': 20,
    });
  });

  test('FR-TRD-22 iptal gövdesiz gider, emrin yeni hâli döner', () async {
    answerWith((_, _) => _order);
    final order = await orders.cancelOrder(501);
    final request = http.requests.single;
    expect((request.method, request.path), ('POST', '/orders/501/cancel'));
    expect(request.data, isNull);
    expect(order.status, OrderStatus.cancelled);
  });

  test('FR-PRT-02 portföyler sayfasız listedir', () async {
    answerWith(
      (_, _) => [
        {'id': 20, 'cashBalance': 0, 'totalValue': 100000},
      ],
    );
    final list = await portfolios.getPortfolios();
    expect(http.requests.single.path, '/portfolios');
    expect(http.requests.single.queryParameters, isEmpty);
    expect(list.single.isPersonal, isTrue);
  });

  test('FR-PRT-03 portföy numarasıyla okunur', () async {
    answerWith(
      (_, _) => {
        'id': 20,
        'cashBalance': 100000,
        'reservedCash': 0,
        'availableCash': 100000,
        'holdingsValue': 0,
        'totalValue': 100000,
        'startingBalance': 100000,
        'profitLoss': 0,
        'holdings': <Object>[],
      },
    );
    final portfolio = await portfolios.getPortfolio(20);
    expect(http.requests.single.path, '/portfolios/20');
    expect(portfolio.holdings, isEmpty);
  });

  test('FR-PRT-07 işlem geçmişi sayfa sayfa okunur', () async {
    answerWith((_, _) => _page(_trade));
    final trades = await portfolios.getTrades(20, page: 0, size: 20);
    expect(http.requests.single.path, '/portfolios/20/trades');
    expect(http.requests.single.queryParameters, {'page': 0, 'size': 20});
    expect(trades.content.single.commission, 6.37);
  });
}
