// P06 – Emir repository arayüzü
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/models/order_request.dart';
import 'package:borsalig_mobile/models/page_result.dart';

abstract interface class IOrderRepository {
  /// Dönen emir gerçekleşmiş veya kuyruğa alınmış olabilir, `status` söyler.
  Future<Order> createOrder(OrderRequest request);

  /// Portföyün emirleri, yeniden eskiye. [status] null ise hepsi.
  Future<PageResult<Order>> getOrders({
    required int portfolioId,
    required OrderStatus? status,
    required int page,
    required int size,
  });

  Future<Order> cancelOrder(int id);
}
