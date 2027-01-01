// P13 – Simülatör ve piyasa olayı provider'ı
import 'package:borsalig_mobile/models/market_event.dart';
import 'package:borsalig_mobile/models/simulator_status.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/repositories/impl/simulator_repository_impl.dart';
import 'package:borsalig_mobile/repositories/simulator_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final simulatorRepositoryProvider = Provider<ISimulatorRepository>(
  (ref) => SimulatorRepositoryImpl(ref.watch(apiClientProvider)),
);

/// Simülatörün durumu. `autoDispose`: sekme her açıldığında yeniden okunur.
final simulatorProvider =
    AsyncNotifierProvider.autoDispose<SimulatorNotifier, SimulatorStatus>(
      SimulatorNotifier.new,
    );

class SimulatorNotifier extends AsyncNotifier<SimulatorStatus> {
  ISimulatorRepository get _repository => ref.read(simulatorRepositoryProvider);

  @override
  Future<SimulatorStatus> build() => _repository.getStatus();

  Future<void> pause() => _change(_repository.pause());

  Future<void> resume() => _change(_repository.resume());

  /// Cevap yeni durumdur, yeniden okunmaz.
  Future<void> _change(Future<SimulatorStatus> request) async {
    final status = await request;
    if (ref.mounted) state = AsyncData(status);
  }

  /// Fiyatı değişen varlık sayısını döner. Simülatörün durumu okunamasa da
  /// çalışır. İstek bir kez gider: yinelense fiyat iki kez değişirdi (M27).
  Future<int> triggerEvent(MarketEventRequest request) =>
      _repository.triggerEvent(request);
}
