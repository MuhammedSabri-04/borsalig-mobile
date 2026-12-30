// P06 – Emir isteği
import 'package:borsalig_mobile/models/order.dart';

/// `POST /orders` gövdesi (API'de `DtoOrderIU`).
class OrderRequest {
  const OrderRequest({
    required this.portfolioId,
    required this.instrumentId,
    required this.side,
    required this.quantity,
  });

  final int portfolioId;
  final int instrumentId;
  final OrderSide side;
  final int quantity;

  Map<String, dynamic> toJson() => {
    'portfolioId': portfolioId,
    'instrumentId': instrumentId,
    'side': side.code,
    // Sadece piyasa emri vardır (FR-TRD-09).
    'type': 'MARKET',
    'quantity': quantity,
  };
}
