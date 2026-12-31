// P08 – İzleme listesi repository arayüzü
import 'package:borsalig_mobile/models/watchlist.dart';

abstract interface class IWatchlistRepository {
  /// Oluşturulma sırasıyla, sayfasız.
  Future<List<Watchlist>> getWatchlists();

  Future<Watchlist> createWatchlist(String name);

  Future<Watchlist> renameWatchlist(int id, String name);

  Future<void> deleteWatchlist(int id);

  /// Güncel hâliyle listeyi döndürür.
  Future<Watchlist> addItem(int id, int instrumentId);

  Future<void> removeItem(int id, int instrumentId);
}
