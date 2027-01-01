// P13 – Piyasa olayı

/// Olayın neyi etkilediği (API'de `targetType`).
enum MarketEventTarget {
  market('MARKET', 'Piyasa'),
  sector('SECTOR', 'Sektör');

  const MarketEventTarget(this.code, this.label);

  final String code;
  final String label;
}

/// `POST /admin/market-events` gövdesi (API'de `DtoMarketEventIU`).
class MarketEventRequest {
  const MarketEventRequest({
    required this.target,
    required this.targetId,
    required this.percent,
  });

  final MarketEventTarget target;

  /// Piyasanın veya sektörün numarası.
  final int targetId;

  /// Düşüşte eksidir. 2,5 = %2,5.
  final double percent;

  Map<String, dynamic> toJson() => {
    'targetType': target.code,
    'targetId': targetId,
    'percent': percent,
  };
}
