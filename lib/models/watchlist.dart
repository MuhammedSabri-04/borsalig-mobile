// P08 – İzleme listesi modeli

/// Kullanıcının takip listesi (API'de `DtoWatchlist`).
class Watchlist {
  const Watchlist({required this.id, required this.name, required this.items});

  factory Watchlist.fromJson(Map<String, dynamic> json) => Watchlist(
    id: json['id'] as int,
    name: json['name'] as String,
    items: [
      for (final item in json['items'] as List)
        WatchlistItem.fromJson(item as Map<String, dynamic>),
    ],
  );

  final int id;
  final String name;

  /// Backend'in sırasıyla: sembole göre.
  final List<WatchlistItem> items;

  bool contains(int instrumentId) =>
      items.any((item) => item.instrumentId == instrumentId);
}

/// Listedeki varlık (API'de `DtoWatchlistItem`). Piyasası ve sektörü gelmez.
class WatchlistItem {
  const WatchlistItem({
    required this.instrumentId,
    required this.symbol,
    required this.name,
    required this.currentPrice,
    required this.active,
  });

  factory WatchlistItem.fromJson(Map<String, dynamic> json) => WatchlistItem(
    instrumentId: json['instrumentId'] as int,
    symbol: json['symbol'] as String,
    name: json['name'] as String,
    currentPrice: (json['currentPrice'] as num).toDouble(),
    active: json['active'] as bool,
  );

  final int instrumentId;
  final String symbol;
  final String name;
  final double currentPrice;

  /// Pasif varlık listede kalır.
  final bool active;
}
