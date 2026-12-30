// P05 – Testler için sahte piyasa repository'si
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/market.dart';
import 'package:borsalig_mobile/models/sector.dart';
import 'package:borsalig_mobile/repositories/market_repository.dart';

import 'test_market_data.dart' as data;

/// Gelen istekleri sayar. [error] doluysa hata verir, [gate] doluysa test onu
/// tamamlayana kadar cevap vermez.
class FakeMarketRepository implements IMarketRepository {
  FakeMarketRepository({List<Market>? markets, this.sectors = data.sectors})
    : markets = markets ?? data.markets;

  List<Market> markets;
  List<Sector> sectors;
  ApiException? error;
  Completer<void>? gate;

  int marketRequests = 0;
  int sectorRequests = 0;

  Future<T> _answer<T>(T value) async {
    final failure = error;
    await gate?.future;
    if (failure != null) throw failure;
    return value;
  }

  @override
  Future<List<Market>> getMarkets() {
    marketRequests++;
    return _answer(markets);
  }

  @override
  Future<List<Sector>> getSectors() {
    sectorRequests++;
    return _answer(sectors);
  }
}
