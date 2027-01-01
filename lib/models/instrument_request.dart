// P13 – Varlık ekleme ve düzenleme istekleri

/// `POST /admin/instruments` gövdesi (API'de `DtoInstrumentCreateIU`).
class InstrumentCreateRequest {
  const InstrumentCreateRequest({
    required this.marketId,
    required this.sectorId,
    required this.symbol,
    required this.name,
    required this.initialPrice,
  });

  final int marketId;
  final int sectorId;
  final String symbol;
  final String name;

  /// Sonraki fiyatları backend belirler.
  final double initialPrice;

  Map<String, dynamic> toJson() => {
    'marketId': marketId,
    'sectorId': sectorId,
    'symbol': symbol,
    'name': name,
    'initialPrice': initialPrice,
  };
}

/// `PUT /admin/instruments/{id}` gövdesi (API'de `DtoInstrumentUpdateIU`).
/// Üç alan da zorunludur, değişmeyen de gönderilir (FR-MKT-11).
class InstrumentUpdateRequest {
  const InstrumentUpdateRequest({
    required this.name,
    required this.sectorId,
    required this.active,
  });

  final String name;
  final int sectorId;
  final bool active;

  Map<String, dynamic> toJson() => {
    'name': name,
    'sectorId': sectorId,
    'active': active,
  };
}
