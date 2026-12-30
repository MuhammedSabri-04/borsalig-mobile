// P06 – Emir ve işlem modeli testleri
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/models/order_request.dart';
import 'package:borsalig_mobile/models/trade.dart';
import 'package:flutter_test/flutter_test.dart';

/// 09 bölüm 5.6'daki gerçekleşen emir.
const _filled = {
  'id': 501,
  'portfolioId': 20,
  'instrumentId': 1,
  'symbol': 'THYAO',
  'side': 'BUY',
  'type': 'MARKET',
  'quantity': 10,
  'status': 'FILLED',
  'createdAt': '2026-12-24T14:30:58',
  'price': 318.4000,
  'commission': 6.37,
  'executedAt': '2026-12-24T14:31:00',
  'rejectReason': null,
  'reservedAmount': null,
  'reservedQuantity': null,
};

void main() {
  test('FR-TRD-02 gerçekleşen emrin alanları okunur', () {
    final order = Order.fromJson(_filled);
    expect(order.side, OrderSide.buy);
    expect(order.status, OrderStatus.filled);
    expect((order.price, order.commission), (318.4, 6.37));
    expect(order.executedAt, DateTime(2026, 12, 24, 14, 31));
    expect(order.reservedAmount, isNull);
  });

  test('FR-TRD-25 bekleyen alımın bloke tutarı okunur', () {
    final order = Order.fromJson({
      ..._filled,
      'status': 'PENDING',
      'price': null,
      'commission': null,
      'executedAt': null,
      'reservedAmount': 1848,
    });
    expect(order.status, OrderStatus.pending);
    expect(order.reservedAmount, 1848.0);
    expect(order.executedAt, isNull);
    expect(order.price, isNull);
  });

  test('NFR-API-03 bilinmeyen durum ve yön kodu olduğu gibi yazılır', () {
    final order = Order.fromJson({
      ..._filled,
      'side': 'SHORT',
      'status': 'EXPIRED',
      'yeniAlan': 1,
    });
    expect((order.side, order.status), (null, null));
    expect((order.sideLabel, order.statusLabel), ('SHORT', 'EXPIRED'));
  });

  test('NFR-API-03 bilinen durum ve yönlerin Türkçe adı vardır', () {
    expect(
      [for (final side in OrderSide.values) side.label],
      ['Alım', 'Satım'],
    );
    expect(
      [for (final status in OrderStatus.values) status.label],
      ['Bekliyor', 'Gerçekleşti', 'Reddedildi', 'İptal edildi'],
    );
  });

  test('FR-TRD-09 istek her zaman piyasa emridir', () {
    const request = OrderRequest(
      portfolioId: 20,
      instrumentId: 1,
      side: OrderSide.sell,
      quantity: 10,
    );
    expect(request.toJson(), {
      'portfolioId': 20,
      'instrumentId': 1,
      'side': 'SELL',
      'type': 'MARKET',
      'quantity': 10,
    });
  });

  test('FR-PRT-07 işlem okunur, bilinmeyen yön kodu kalır', () {
    const json = {
      'id': 410,
      'orderId': 501,
      'instrumentId': 1,
      'symbol': 'THYAO',
      'side': 'SELL',
      'quantity': 10,
      'price': 318,
      'commission': 6.37,
      'executedAt': '2026-12-24T14:31:00',
    };
    final trade = Trade.fromJson(json);
    expect(trade.sideLabel, 'Satım');
    expect(trade.price, 318.0);
    expect(trade.executedAt, DateTime(2026, 12, 24, 14, 31));
    expect(Trade.fromJson({...json, 'side': 'SHORT'}).sideLabel, 'SHORT');
  });
}
