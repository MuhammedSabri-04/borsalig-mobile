// P05 – Piyasa repository implementasyonu
import 'package:borsalig_mobile/models/market.dart';
import 'package:borsalig_mobile/models/sector.dart';
import 'package:borsalig_mobile/repositories/market_repository.dart';
import 'package:borsalig_mobile/services/api_client.dart';

class MarketRepositoryImpl implements IMarketRepository {
  MarketRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<Market>> getMarkets() async {
    final data = await _api.get('/markets');
    return [
      for (final item in data as List)
        Market.fromJson(item as Map<String, dynamic>),
    ];
  }

  @override
  Future<List<Sector>> getSectors() async {
    final data = await _api.get('/sectors');
    return [
      for (final item in data as List)
        Sector.fromJson(item as Map<String, dynamic>),
    ];
  }
}
