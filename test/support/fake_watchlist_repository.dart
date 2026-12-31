// P08 – Testler için sahte izleme listesi repository'si
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/watchlist.dart';
import 'package:borsalig_mobile/repositories/watchlist_repository.dart';

import 'test_market_data.dart' as data;

const watchlistNotFound = ApiException(
  status: 404,
  message: 'İzleme listesi bulunamadı',
);
const nameTaken = ApiException(
  status: 409,
  message: 'Bu adla bir listeniz var',
);
const alreadyInList = ApiException(
  status: 409,
  message: 'Bu varlık listede zaten var',
);
const notInList = ApiException(status: 404, message: 'Bu varlık listede yok');

/// Adı [symbols] olan varlıklardan bir liste. Bilgileri `test_market_data`'dan
/// gelir.
Watchlist watchlist(int id, String name, [List<String> symbols = const []]) =>
    Watchlist(
      id: id,
      name: name,
      items: [
        for (final item in data.instruments)
          if (symbols.contains(item.symbol)) itemOf(item.id),
      ],
    );

WatchlistItem itemOf(int instrumentId, {bool active = true}) {
  final found = data.instruments.firstWhere((item) => item.id == instrumentId);
  return WatchlistItem(
    instrumentId: found.id,
    symbol: found.symbol,
    name: found.name,
    currentPrice: found.currentPrice,
    active: active,
  );
}

/// Gelen istekleri kaydeder, yazma işlemlerini sahte listelere uygular ve
/// backend'in 404 ile 409'unu verir. [error] doluysa hata verir, [gate]
/// doluysa test onu tamamlayana kadar cevap vermez.
class FakeWatchlistRepository implements IWatchlistRepository {
  FakeWatchlistRepository({List<Watchlist>? lists}) : lists = lists ?? [];

  /// Oluşturulma sırasıyla.
  List<Watchlist> lists;
  ApiException? error;

  /// Sadece yazma işlemlerinin hatası.
  ApiException? writeError;
  Completer<void>? gate;

  int listRequests = 0;
  final created = <String>[];
  final renamed = <(int, String)>[];
  final deleted = <int>[];
  final added = <(int, int)>[];
  final removed = <(int, int)>[];

  Future<T> _answer<T>(T Function() value, [ApiException? ownError]) async {
    // Cevap istek anında belirlenir: test sonradan değiştirirse eski cevap gelir.
    final failure = ownError ?? error;
    final answer = failure == null ? value() : null;
    await gate?.future;
    if (failure != null) throw failure;
    return answer as T;
  }

  Watchlist? _find(int id) => lists.where((item) => item.id == id).firstOrNull;

  /// Listeyi [items] ile değiştirir, varlıkları sembole göre dizer.
  Watchlist _replace(
    Watchlist list, {
    String? name,
    List<WatchlistItem>? items,
  }) {
    final next = Watchlist(
      id: list.id,
      name: name ?? list.name,
      items: [...items ?? list.items]
        ..sort((a, b) => a.symbol.compareTo(b.symbol)),
    );
    lists = [for (final item in lists) item.id == list.id ? next : item];
    return next;
  }

  bool _isTaken(String name, {int? except}) =>
      lists.any((item) => item.name == name && item.id != except);

  @override
  Future<List<Watchlist>> getWatchlists() {
    listRequests++;
    return _answer(() => lists);
  }

  @override
  Future<Watchlist> createWatchlist(String name) {
    created.add(name);
    return _answer(() {
      final list = Watchlist(id: 100 + created.length, name: name, items: []);
      lists = [...lists, list];
      return list;
    }, writeError ?? (_isTaken(name) ? nameTaken : null));
  }

  @override
  Future<Watchlist> renameWatchlist(int id, String name) {
    renamed.add((id, name));
    return _answer(
      () => _replace(_find(id)!, name: name),
      writeError ??
          (_find(id) == null
              ? watchlistNotFound
              : _isTaken(name, except: id)
              ? nameTaken
              : null),
    );
  }

  @override
  Future<void> deleteWatchlist(int id) {
    deleted.add(id);
    return _answer(
      () => lists = [
        for (final item in lists)
          if (item.id != id) item,
      ],
      writeError ?? (_find(id) == null ? watchlistNotFound : null),
    );
  }

  @override
  Future<Watchlist> addItem(int id, int instrumentId) {
    added.add((id, instrumentId));
    final list = _find(id);
    return _answer(
      () => _replace(list!, items: [...list.items, itemOf(instrumentId)]),
      writeError ??
          (list == null
              ? watchlistNotFound
              : list.contains(instrumentId)
              ? alreadyInList
              : null),
    );
  }

  @override
  Future<void> removeItem(int id, int instrumentId) {
    removed.add((id, instrumentId));
    final list = _find(id);
    return _answer(
      () => _replace(
        list!,
        items: [
          for (final item in list.items)
            if (item.instrumentId != instrumentId) item,
        ],
      ),
      writeError ??
          (list == null
              ? watchlistNotFound
              : list.contains(instrumentId)
              ? null
              : notInList),
    );
  }
}
