// P06 – İşlem modeli
import 'package:borsalig_mobile/models/order.dart';

/// Gerçekleşmiş alım veya satım (API'de `DtoTrade`).
class Trade {
  const Trade({
    required this.id,
    required this.orderId,
    required this.instrumentId,
    required this.symbol,
    required this.sideCode,
    required this.quantity,
    required this.price,
    required this.commission,
    required this.executedAt,
  });

  factory Trade.fromJson(Map<String, dynamic> json) => Trade(
    id: json['id'] as int,
    orderId: json['orderId'] as int,
    instrumentId: json['instrumentId'] as int,
    symbol: json['symbol'] as String,
    sideCode: json['side'] as String,
    quantity: json['quantity'] as int,
    price: (json['price'] as num).toDouble(),
    commission: (json['commission'] as num).toDouble(),
    executedAt: DateTime.parse(json['executedAt'] as String),
  );

  final int id;
  final int orderId;
  final int instrumentId;
  final String symbol;
  final String sideCode;
  final int quantity;
  final double price;
  final double commission;
  final DateTime executedAt;

  String get sideLabel => OrderSide.fromCode(sideCode)?.label ?? sideCode;
}
