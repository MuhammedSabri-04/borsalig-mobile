// P05 – Varlık provider'ları
import 'package:borsalig_mobile/models/instrument.dart';
import 'package:borsalig_mobile/models/instrument_filter.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/models/price_point.dart';
import 'package:borsalig_mobile/models/priced_instrument.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/providers/paged_notifier.dart';
import 'package:borsalig_mobile/providers/periodic_refresh.dart';
import 'package:borsalig_mobile/providers/settings_providers.dart';
import 'package:borsalig_mobile/repositories/impl/instrument_repository_impl.dart';
import 'package:borsalig_mobile/repositories/instrument_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final instrumentRepositoryProvider = Provider<IInstrumentRepository>(
  (ref) => InstrumentRepositoryImpl(ref.watch(apiClientProvider)),
);

/// `family`: her süzgecin kendi provider'ı vardır. Süzgeç değişince ekran
/// yenisini dinler, eskisinin geç gelen cevabı ekrana ulaşmaz (FR-MOB-14).
final instrumentsProvider = AsyncNotifierProvider.autoDispose
    .family<
      InstrumentsNotifier,
      PagedState<PricedInstrument>,
      InstrumentFilter
    >(InstrumentsNotifier.new);

class InstrumentsNotifier extends PagedNotifier<PricedInstrument>
    with PeriodicRefresh<PagedState<PricedInstrument>> {
  InstrumentsNotifier(this.filter);

  final InstrumentFilter filter;

  @override
  Future<PagedState<PricedInstrument>> build() {
    refreshEvery(Duration(seconds: ref.watch(refreshSecondsProvider)));
    return super.build();
  }

  @override
  Future<PageResult<PricedInstrument>> fetchPage(int page, int size) async {
    final result = await ref
        .read(instrumentRepositoryProvider)
        .getInstruments(filter, page: page, size: size);
    return PageResult(
      content: [
        for (final instrument in result.content) PricedInstrument(instrument),
      ],
      page: result.page,
      totalPages: result.totalPages,
    );
  }

  @override
  Object idOf(PricedInstrument item) => item.instrument.id;

  /// Periyodik yenileme: her satırın yönü ekrandaki fiyata göre belirlenir.
  @override
  Future<PagedState<PricedInstrument>> fetch() async {
    final fresh = await refetchLoaded();
    final shown = {
      for (final PricedInstrument(:instrument) in state.requireValue.items)
        instrument.id: instrument.currentPrice,
    };
    return PagedState(
      items: [
        for (final PricedInstrument(:instrument) in fresh.items)
          PricedInstrument(
            instrument,
            PriceDirection.between(
              shown[instrument.id],
              instrument.currentPrice,
            ),
          ),
      ],
      pages: fresh.pages,
      hasMore: fresh.hasMore,
      isLoadingMore: fresh.isLoadingMore,
      moreError: fresh.moreError,
    );
  }
}

final instrumentProvider = AsyncNotifierProvider.autoDispose
    .family<InstrumentNotifier, Instrument, int>(InstrumentNotifier.new);

class InstrumentNotifier extends AsyncNotifier<Instrument>
    with PeriodicRefresh<Instrument> {
  InstrumentNotifier(this.id);

  final int id;

  @override
  Future<Instrument> build() {
    refreshEvery(Duration(seconds: ref.watch(refreshSecondsProvider)));
    return fetch();
  }

  @override
  Future<Instrument> fetch() =>
      ref.read(instrumentRepositoryProvider).getInstrument(id);
}

/// Grafiğin verisi: hangi varlık, son kaç kayıt.
typedef PriceRange = ({int id, int limit});

final pricesProvider = AsyncNotifierProvider.autoDispose
    .family<PricesNotifier, List<PricePoint>, PriceRange>(PricesNotifier.new);

class PricesNotifier extends AsyncNotifier<List<PricePoint>>
    with PeriodicRefresh<List<PricePoint>> {
  PricesNotifier(this.range);

  /// Backend dakikada bir kayıt yazar.
  static const interval = Duration(seconds: 60);

  final PriceRange range;

  @override
  Future<List<PricePoint>> build() {
    refreshEvery(interval);
    return fetch();
  }

  @override
  Future<List<PricePoint>> fetch() => ref
      .read(instrumentRepositoryProvider)
      .getPrices(range.id, limit: range.limit);
}
