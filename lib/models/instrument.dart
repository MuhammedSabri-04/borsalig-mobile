// P05 – Varlık modeli

/// Alınıp satılan varlık ve son fiyatı (API'de `DtoInstrument`).
class Instrument {
  const Instrument({
    required this.id,
    required this.symbol,
    required this.name,
    required this.marketCode,
    required this.sectorId,
    required this.sectorName,
    required this.currentPrice,
    required this.active,
  });

  factory Instrument.fromJson(Map<String, dynamic> json) => Instrument(
    id: json['id'] as int,
    symbol: json['symbol'] as String,
    name: json['name'] as String,
    marketCode: json['marketCode'] as String,
    sectorId: json['sectorId'] as int,
    sectorName: json['sectorName'] as String,
    currentPrice: (json['currentPrice'] as num).toDouble(),
    active: json['active'] as bool,
  );

  final int id;
  final String symbol;
  final String name;

  /// `Market.code` ile eşleşir.
  final String marketCode;
  final int sectorId;
  final String sectorName;
  final double currentPrice;
  final bool active;
}
