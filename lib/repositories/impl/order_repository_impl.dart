// P06 – Emir repository implementasyonu
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/models/order_request.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/repositories/order_repository.dart';
import 'package:borsalig_mobile/services/api_client.dart';

class OrderRepositoryImpl implements IOrderRepository {
  OrderRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<Order> createOrder(OrderRequest request) async {
    final data = await _api.post('/orders', data: request.toJson());
    return Order.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<PageResult<Order>> getOrders({
    required int portfolioId,
    required OrderStatus? status,
    required int page,
    required int size,
  }) async {
    final data = await _api.get(
      '/orders',
      query: {
        'portfolioId': portfolioId,
        'status': ?status?.code,
        'page': page,
        'size': size,
      },
    );
    return PageResult.fromJson(data as Map<String, dynamic>, Order.fromJson);
  }

  @override
  Future<Order> cancelOrder(int id) async {
    final data = await _api.post('/orders/$id/cancel');
    return Order.fromJson(data as Map<String, dynamic>);
  }
}
