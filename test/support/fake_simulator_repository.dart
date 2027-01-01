// P13 – Testler için sahte simülatör repository'si
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/market_event.dart';
import 'package:borsalig_mobile/models/simulator_status.dart';
import 'package:borsalig_mobile/repositories/simulator_repository.dart';

/// Gelen istekleri kaydeder, "durdur" ve "başlat" durumu değiştirir. [error]
/// sadece durumun okunmasını, [writeError] yazma işlemlerini bozar. [writeGate]
/// doluysa yazma işlemi, test onu tamamlayana kadar cevap vermez.
class FakeSimulatorRepository implements ISimulatorRepository {
  bool isRunning = true;
  int intervalSeconds = 5;

  /// Olayın etkilediği varlık sayısı.
  int affected = 2;
  ApiException? error;
  ApiException? writeError;
  Completer<void>? writeGate;

  int statusRequests = 0;
  int pauses = 0;
  int resumes = 0;
  final events = <MarketEventRequest>[];

  SimulatorStatus get _status =>
      SimulatorStatus(isRunning: isRunning, intervalSeconds: intervalSeconds);

  Future<T> _write<T>(T Function() value) async {
    final failure = writeError;
    final answer = failure == null ? value() : null;
    await writeGate?.future;
    if (failure != null) throw failure;
    return answer as T;
  }

  @override
  Future<SimulatorStatus> getStatus() async {
    statusRequests++;
    if (error case final failure?) throw failure;
    return _status;
  }

  @override
  Future<SimulatorStatus> pause() {
    pauses++;
    return _write(() {
      isRunning = false;
      return _status;
    });
  }

  @override
  Future<SimulatorStatus> resume() {
    resumes++;
    return _write(() {
      isRunning = true;
      return _status;
    });
  }

  @override
  Future<int> triggerEvent(MarketEventRequest request) {
    events.add(request);
    return _write(() => affected);
  }
}
