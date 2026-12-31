// P08 – İzleme listesi provider'ları
import 'package:borsalig_mobile/models/watchlist.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/repositories/impl/watchlist_repository_impl.dart';
import 'package:borsalig_mobile/repositories/watchlist_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final watchlistRepositoryProvider = Provider<IWatchlistRepository>(
  (ref) => WatchlistRepositoryImpl(ref.watch(apiClientProvider)),
);

/// Kullanıcının listeleri ve içindekiler. Periyodik yenilenmez.
final watchlistsProvider = FutureProvider.autoDispose<List<Watchlist>>(
  (ref) => ref.watch(watchlistRepositoryProvider).getWatchlists(),
);

/// Listeleri değiştiren istekler. Ekran kapansa da istek ve sonrasındaki
/// yenileme tamamlansın diye uygulamanın ömründedir.
final watchlistActionsProvider = Provider<WatchlistActions>(
  WatchlistActions.new,
);

class WatchlistActions {
  WatchlistActions(this._ref);

  final Ref _ref;

  IWatchlistRepository get _repository =>
      _ref.read(watchlistRepositoryProvider);

  Future<Watchlist> create(String name) =>
      _send(() => _repository.createWatchlist(name));

  Future<Watchlist> rename(int id, String name) =>
      _send(() => _repository.renameWatchlist(id, name));

  Future<void> delete(int id) => _send(() => _repository.deleteWatchlist(id));

  Future<Watchlist> addItem(int id, int instrumentId) =>
      _send(() => _repository.addItem(id, instrumentId));

  Future<void> removeItem(int id, int instrumentId) =>
      _send(() => _repository.removeItem(id, instrumentId));

  /// İsteği bir kez gönderir. Sonuç ne olursa olsun listeler yeniden okunur:
  /// cevabı gelmeyen istek de yapılmış, liste başka cihazdan değişmiş olabilir.
  Future<T> _send<T>(Future<T> Function() request) async {
    try {
      return await request();
    } finally {
      _ref.invalidate(watchlistsProvider);
    }
  }
}
