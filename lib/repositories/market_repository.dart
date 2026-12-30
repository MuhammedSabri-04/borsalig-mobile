// P05 – Piyasa repository arayüzü
import 'package:borsalig_mobile/models/market.dart';
import 'package:borsalig_mobile/models/sector.dart';

abstract interface class IMarketRepository {
  Future<List<Market>> getMarkets();

  Future<List<Sector>> getSectors();
}
