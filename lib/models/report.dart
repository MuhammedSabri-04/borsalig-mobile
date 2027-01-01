// P10 – Rapor modeli

/// Günün özeti (API'de `DtoReport`). Bütün sayıları backend hesaplar, "bugün"
/// İstanbul gününe göredir.
class Report {
  const Report({
    required this.activeUserCount,
    required this.activeLeagueCount,
    required this.todayTradeCount,
    required this.todayVolume,
    required this.topInstruments,
    required this.volumeByMarket,
  });

  factory Report.fromJson(Map<String, dynamic> json) => Report(
    activeUserCount: json['userCount'] as int,
    activeLeagueCount: json['activeLeagueCount'] as int,
    todayTradeCount: json['todayTradeCount'] as int,
    todayVolume: (json['todayVolume'] as num).toDouble(),
    topInstruments: [
      for (final item in json['topInstruments'] as List)
        TopInstrument.fromJson(item as Map<String, dynamic>),
    ],
    volumeByMarket: [
      for (final item in json['volumeByMarket'] as List)
        MarketVolume.fromJson(item as Map<String, dynamic>),
    ],
  );

  /// API'deki adı `userCount`, ama sadece aktif kullanıcılar sayılır.
  final int activeUserCount;
  final int activeLeagueCount;
  final int todayTradeCount;
  final double todayVolume;

  /// En fazla 5, çoktan aza.
  final List<TopInstrument> topInstruments;

  /// Bugün işlemi olmayan piyasa listede yoktur.
  final List<MarketVolume> volumeByMarket;
}

/// En çok işlem gören varlık (API'de `DtoInstrumentTradeCount`).
class TopInstrument {
  const TopInstrument({required this.symbol, required this.tradeCount});

  factory TopInstrument.fromJson(Map<String, dynamic> json) => TopInstrument(
    symbol: json['symbol'] as String,
    tradeCount: json['tradeCount'] as int,
  );

  final String symbol;
  final int tradeCount;
}

/// Piyasanın bugünkü hacmi (API'de `DtoMarketVolume`).
class MarketVolume {
  const MarketVolume({required this.marketCode, required this.volume});

  factory MarketVolume.fromJson(Map<String, dynamic> json) => MarketVolume(
    marketCode: json['marketCode'] as String,
    volume: (json['volume'] as num).toDouble(),
  );

  final String marketCode;
  final double volume;
}
