// P05 – Piyasa provider'ları
import 'package:borsalig_mobile/models/market.dart';
import 'package:borsalig_mobile/models/sector.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/providers/periodic_refresh.dart';
import 'package:borsalig_mobile/repositories/impl/market_repository_impl.dart';
import 'package:borsalig_mobile/repositories/market_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final marketRepositoryProvider = Provider<IMarketRepository>(
  (ref) => MarketRepositoryImpl(ref.watch(apiClientProvider)),
);

/// `autoDispose`: dinleyen ekran kalmayınca veri silinir, çıkış yapan
/// kullanıcının listesi sonrakine kalmaz.
final marketsProvider =
    AsyncNotifierProvider.autoDispose<MarketsNotifier, List<Market>>(
      MarketsNotifier.new,
    );

class MarketsNotifier extends AsyncNotifier<List<Market>>
    with PeriodicRefresh<List<Market>> {
  /// Durum sadece açılış ve kapanışta değişir.
  static const interval = Duration(seconds: 60);

  @override
  Future<List<Market>> build() {
    refreshEvery(interval);
    return fetch();
  }

  @override
  Future<List<Market>> fetch() =>
      ref.read(marketRepositoryProvider).getMarkets();
}

final sectorsProvider = FutureProvider.autoDispose<List<Sector>>(
  (ref) => ref.watch(marketRepositoryProvider).getSectors(),
);
