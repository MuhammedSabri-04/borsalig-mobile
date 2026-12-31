// P08 – Fiyat alarmı modeli

enum AlertCondition {
  above('ABOVE', 'Fiyat üstüne çıkınca'),
  below('BELOW', 'Fiyat altına inince');

  const AlertCondition(this.code, this.label);

  final String code;
  final String label;

  static AlertCondition? fromCode(String? code) {
    for (final value in values) {
      if (value.code == code) return value;
    }
    return null;
  }
}

/// Kurulmuş alarm (API'de `DtoAlert`). Ne zaman tetikleneceğine backend karar
/// verir, düzenlenmez (M25).
class PriceAlert {
  const PriceAlert({
    required this.id,
    required this.instrumentId,
    required this.symbol,
    required this.name,
    required this.conditionCode,
    required this.targetPrice,
    required this.active,
    required this.createdAt,
    this.triggeredAt,
  });

  factory PriceAlert.fromJson(Map<String, dynamic> json) => PriceAlert(
    id: json['id'] as int,
    instrumentId: json['instrumentId'] as int,
    symbol: json['symbol'] as String,
    name: json['name'] as String,
    conditionCode: json['condition'] as String,
    targetPrice: (json['targetPrice'] as num).toDouble(),
    active: json['active'] as bool,
    createdAt: DateTime.parse(json['createdAt'] as String),
    triggeredAt: switch (json['triggeredAt']) {
      final String time => DateTime.parse(time),
      _ => null,
    },
  );

  final int id;
  final int instrumentId;
  final String symbol;
  final String name;
  final String conditionCode;
  final double targetPrice;

  /// Tetiklenince false olur ve bir daha değişmez.
  final bool active;
  final DateTime createdAt;

  /// Tetiklenmediyse null.
  final DateTime? triggeredAt;

  /// Bilinmeyen koşul gelirse kodu yazılır.
  String get conditionLabel =>
      AlertCondition.fromCode(conditionCode)?.label ?? conditionCode;

  String get statusLabel => active ? 'Aktif' : 'Tetiklendi';
}
