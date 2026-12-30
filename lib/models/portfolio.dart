// P06 – Portföy modeli

/// Portföyün değerleri ve pozisyonları (API'de `DtoPortfolio`). Hepsini
/// backend hesaplar, mobil toplamaz ve düzeltmez (B11).
class Portfolio {
  const Portfolio({
    required this.id,
    required this.cashBalance,
    required this.reservedCash,
    required this.availableCash,
    required this.holdingsValue,
    required this.totalValue,
    required this.startingBalance,
    required this.profitLoss,
    required this.holdings,
  });

  factory Portfolio.fromJson(Map<String, dynamic> json) => Portfolio(
    id: json['id'] as int,
    cashBalance: (json['cashBalance'] as num).toDouble(),
    reservedCash: (json['reservedCash'] as num).toDouble(),
    availableCash: (json['availableCash'] as num).toDouble(),
    holdingsValue: (json['holdingsValue'] as num).toDouble(),
    totalValue: (json['totalValue'] as num).toDouble(),
    startingBalance: (json['startingBalance'] as num).toDouble(),
    profitLoss: (json['profitLoss'] as num).toDouble(),
    holdings: [
      for (final item in json['holdings'] as List)
        Holding.fromJson(item as Map<String, dynamic>),
    ],
  );

  final int id;

  /// Bloke nakdi de içerir.
  final double cashBalance;
  final double reservedCash;
  final double availableCash;
  final double holdingsValue;
  final double totalValue;
  final double startingBalance;
  final double profitLoss;
  final List<Holding> holdings;

  /// Elde yoksa null.
  Holding? holdingOf(int instrumentId) => holdings
      .where((holding) => holding.instrumentId == instrumentId)
      .firstOrNull;
}

/// Portföydeki bir varlık (API'de `DtoHolding`).
class Holding {
  const Holding({
    required this.instrumentId,
    required this.symbol,
    required this.name,
    required this.marketCode,
    required this.quantity,
    required this.reservedQuantity,
    required this.availableQuantity,
    required this.avgCost,
    required this.currentPrice,
    required this.marketValue,
    required this.profitLoss,
    required this.profitLossPercent,
  });

  factory Holding.fromJson(Map<String, dynamic> json) => Holding(
    instrumentId: json['instrumentId'] as int,
    symbol: json['symbol'] as String,
    name: json['name'] as String,
    marketCode: json['marketCode'] as String,
    quantity: json['quantity'] as int,
    reservedQuantity: json['reservedQuantity'] as int,
    availableQuantity: json['availableQuantity'] as int,
    avgCost: (json['avgCost'] as num).toDouble(),
    currentPrice: (json['currentPrice'] as num).toDouble(),
    marketValue: (json['marketValue'] as num).toDouble(),
    profitLoss: (json['profitLoss'] as num).toDouble(),
    profitLossPercent: (json['profitLossPercent'] as num).toDouble(),
  );

  final int instrumentId;
  final String symbol;
  final String name;
  final String marketCode;
  final int quantity;

  /// Bekleyen satışların bloke ettiği adet.
  final int reservedQuantity;

  /// Satılabilecek adet.
  final int availableQuantity;
  final double avgCost;
  final double currentPrice;
  final double marketValue;
  final double profitLoss;

  /// 2,88 = %2,88.
  final double profitLossPercent;
}
