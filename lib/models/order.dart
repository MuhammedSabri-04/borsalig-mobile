// P06 – Emir modeli
enum OrderSide {
  buy('BUY', 'Alım'),
  sell('SELL', 'Satım');

  const OrderSide(this.code, this.label);

  final String code;
  final String label;

  static OrderSide? fromCode(String? code) {
    for (final value in values) {
      if (value.code == code) return value;
    }
    return null;
  }
}

enum OrderStatus {
  pending('PENDING', 'Bekliyor'),
  filled('FILLED', 'Gerçekleşti'),
  rejected('REJECTED', 'Reddedildi'),
  cancelled('CANCELLED', 'İptal edildi');

  const OrderStatus(this.code, this.label);

  final String code;
  final String label;

  static OrderStatus? fromCode(String code) {
    for (final value in values) {
      if (value.code == code) return value;
    }
    return null;
  }
}

/// Verilmiş emir (API'de `DtoOrder`). Null olabilen alanlardan hangilerinin
/// dolu olduğu duruma bağlıdır.
class Order {
  const Order({
    required this.id,
    required this.portfolioId,
    required this.instrumentId,
    required this.symbol,
    required this.sideCode,
    required this.quantity,
    required this.statusCode,
    required this.createdAt,
    this.price,
    this.commission,
    this.executedAt,
    this.rejectReason,
    this.reservedAmount,
    this.reservedQuantity,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'] as int,
    portfolioId: json['portfolioId'] as int,
    instrumentId: json['instrumentId'] as int,
    symbol: json['symbol'] as String,
    sideCode: json['side'] as String,
    quantity: json['quantity'] as int,
    statusCode: json['status'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    price: (json['price'] as num?)?.toDouble(),
    commission: (json['commission'] as num?)?.toDouble(),
    executedAt: switch (json['executedAt']) {
      final String time => DateTime.parse(time),
      _ => null,
    },
    rejectReason: json['rejectReason'] as String?,
    reservedAmount: (json['reservedAmount'] as num?)?.toDouble(),
    reservedQuantity: json['reservedQuantity'] as int?,
  );

  final int id;
  final int portfolioId;
  final int instrumentId;
  final String symbol;
  final String sideCode;
  final int quantity;
  final String statusCode;
  final DateTime createdAt;

  /// Gerçekleşen emirde dolu.
  final double? price;
  final double? commission;
  final DateTime? executedAt;

  /// Reddedilen emirde dolu.
  final String? rejectReason;

  /// Bekleyen alımda tutar, bekleyen satışta adet dolu.
  final double? reservedAmount;
  final int? reservedQuantity;

  OrderSide? get side => OrderSide.fromCode(sideCode);
  OrderStatus? get status => OrderStatus.fromCode(statusCode);

  /// Bilinmeyen değer gelirse kodu yazılır.
  String get sideLabel => side?.label ?? sideCode;
  String get statusLabel => status?.label ?? statusCode;
}
