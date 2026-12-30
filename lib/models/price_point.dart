// P05 – Fiyat geçmişi kaydı

/// Grafiğin bir noktası (API'de `DtoPrice`).
class PricePoint {
  const PricePoint({required this.price, required this.recordedAt});

  factory PricePoint.fromJson(Map<String, dynamic> json) => PricePoint(
    price: (json['price'] as num).toDouble(),
    recordedAt: DateTime.parse(json['recordedAt'] as String),
  );

  final double price;

  /// İstanbul saati. Dönüştürülmeden gösterilir (M27).
  final DateTime recordedAt;
}
