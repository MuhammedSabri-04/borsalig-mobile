// P06 – Testler için sahte emir repository'si
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/models/order_request.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/repositories/order_repository.dart';

import 'test_portfolio_data.dart' as data;

/// Gelen istekleri kaydeder, süzgeci ve sayfayı backend gibi uygular.
/// [error] doluysa hata verir, [gate] doluysa test onu tamamlayana kadar
/// cevap vermez.
class FakeOrderRepository implements IOrderRepository {
  FakeOrderRepository({List<Order>? orders}) : orders = orders ?? [];

  List<Order> orders;
  ApiException? error;

  /// Sadece emir vermenin ve sadece iptalin hatası.
  ApiException? createError;
  ApiException? cancelError;
  Completer<void>? gate;

  /// Yeni emrin durumu. Kapalı piyasada backend `PENDING` döner.
  OrderStatus answerStatus = OrderStatus.filled;

  /// Emir alınınca çalışır, ör. sahte portföyü değiştirir.
  void Function(OrderRequest request)? onCreated;

  final created = <OrderRequest>[];
  final cancelled = <int>[];
  final listRequests =
      <({int portfolioId, OrderStatus? status, int page, int size})>[];

  Future<T> _answer<T>(T Function() value, [ApiException? ownError]) async {
    final failure = ownError ?? error;
    final answer = failure == null ? value() : null;
    await gate?.future;
    if (failure != null) throw failure;
    return answer as T;
  }

  @override
  Future<Order> createOrder(OrderRequest request) {
    created.add(request);
    return _answer(() {
      final order = data.order(
        500 + created.length,
        portfolioId: request.portfolioId,
        instrumentId: request.instrumentId,
        side: request.side,
        quantity: request.quantity,
        status: answerStatus,
      );
      orders = [order, ...orders];
      onCreated?.call(request);
      return order;
    }, createError);
  }

  @override
  Future<PageResult<Order>> getOrders({
    required int portfolioId,
    required OrderStatus? status,
    required int page,
    required int size,
  }) {
    listRequests.add((
      portfolioId: portfolioId,
      status: status,
      page: page,
      size: size,
    ));
    return _answer(() {
      final matching = [
        for (final order in orders)
          if (order.portfolioId == portfolioId &&
              (status == null || order.status == status))
            order,
      ];
      return PageResult(
        content: matching.skip(page * size).take(size).toList(),
        page: page,
        totalPages: (matching.length / size).ceil(),
      );
    });
  }

  @override
  Future<Order> cancelOrder(int id) {
    cancelled.add(id);
    return _answer(() {
      final before = orders.firstWhere((order) => order.id == id);
      final after = data.order(
        id,
        symbol: before.symbol,
        portfolioId: before.portfolioId,
        instrumentId: before.instrumentId,
        side: before.side!,
        quantity: before.quantity,
        status: OrderStatus.cancelled,
      );
      orders = [for (final order in orders) order.id == id ? after : order];
      return after;
    }, cancelError);
  }
}
