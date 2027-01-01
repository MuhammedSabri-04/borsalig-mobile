// P13 – Simülatör repository implementasyonu
import 'package:borsalig_mobile/models/market_event.dart';
import 'package:borsalig_mobile/models/simulator_status.dart';
import 'package:borsalig_mobile/repositories/simulator_repository.dart';
import 'package:borsalig_mobile/services/api_client.dart';

class SimulatorRepositoryImpl implements ISimulatorRepository {
  SimulatorRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<SimulatorStatus> getStatus() async =>
      _status(await _api.get('/admin/simulator'));

  @override
  Future<SimulatorStatus> pause() async =>
      _status(await _api.post('/admin/simulator/pause'));

  @override
  Future<SimulatorStatus> resume() async =>
      _status(await _api.post('/admin/simulator/resume'));

  @override
  Future<int> triggerEvent(MarketEventRequest request) async {
    final data = await _api.post(
      '/admin/market-events',
      data: request.toJson(),
    );
    return (data as Map<String, dynamic>)['affectedInstruments'] as int;
  }

  SimulatorStatus _status(Object? data) =>
      SimulatorStatus.fromJson(data as Map<String, dynamic>);
}
