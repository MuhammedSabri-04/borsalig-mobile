// P13 – Simülatör repository arayüzü
import 'package:borsalig_mobile/models/market_event.dart';
import 'package:borsalig_mobile/models/simulator_status.dart';

/// Fiyat simülatörü ve piyasa olayı.
abstract interface class ISimulatorRepository {
  Future<SimulatorStatus> getStatus();

  /// Yeni durumu döner.
  Future<SimulatorStatus> pause();

  /// Yeni durumu döner.
  Future<SimulatorStatus> resume();

  /// Fiyatı değişen varlık sayısını döner. Hedefte aktif varlık yoksa 0'dır.
  Future<int> triggerEvent(MarketEventRequest request);
}
