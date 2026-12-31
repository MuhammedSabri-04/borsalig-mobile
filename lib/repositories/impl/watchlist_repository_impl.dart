// P08 – İzleme listesi repository implementasyonu
import 'package:borsalig_mobile/models/watchlist.dart';
import 'package:borsalig_mobile/repositories/watchlist_repository.dart';
import 'package:borsalig_mobile/services/api_client.dart';

class WatchlistRepositoryImpl implements IWatchlistRepository {
  WatchlistRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<Watchlist>> getWatchlists() async {
    final data = await _api.get('/watchlists');
    return [
      for (final item in data as List)
        Watchlist.fromJson(item as Map<String, dynamic>),
    ];
  }

  @override
  Future<Watchlist> createWatchlist(String name) async {
    final data = await _api.post('/watchlists', data: {'name': name});
    return Watchlist.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<Watchlist> renameWatchlist(int id, String name) async {
    final data = await _api.put('/watchlists/$id', data: {'name': name});
    return Watchlist.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteWatchlist(int id) => _api.delete('/watchlists/$id');

  @override
  Future<Watchlist> addItem(int id, int instrumentId) async {
    final data = await _api.post(
      '/watchlists/$id/items',
      data: {'instrumentId': instrumentId},
    );
    return Watchlist.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<void> removeItem(int id, int instrumentId) =>
      _api.delete('/watchlists/$id/items/$instrumentId');
}
