// P05 – Testler için sahte varlık repository'si
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/instrument.dart';
import 'package:borsalig_mobile/models/instrument_filter.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/models/price_point.dart';
import 'package:borsalig_mobile/repositories/instrument_repository.dart';

import 'test_market_data.dart' as data;

/// Gelen istekleri kaydeder, süzgeci ve sayfayı backend gibi uygular.
/// [error] doluysa hata verir, [gate] doluysa test onu tamamlayana kadar
/// cevap vermez.
class FakeInstrumentRepository implements IInstrumentRepository {
  FakeInstrumentRepository({
    List<Instrument>? instruments,
    this.prices = const [],
  }) : instruments = instruments ?? data.instruments;

  List<Instrument> instruments;
  List<PricePoint> prices;
  ApiException? error;

  /// Sadece fiyat geçmişinin hatası.
  ApiException? pricesError;
  Completer<void>? gate;

  final listRequests = <({InstrumentFilter filter, int page, int size})>[];
  final detailRequests = <int>[];
  final priceRequests = <({int id, int limit})>[];

  void setPrice(int id, double price) => instruments = [
    for (final item in instruments)
      item.id == id ? data.withPrice(item, price) : item,
  ];

  Future<T> _answer<T>(T Function() value, [ApiException? ownError]) async {
    // Cevap istek anında belirlenir: test sonradan değiştirirse eski cevap gelir.
    final failure = ownError ?? error;
    final answer = failure == null ? value() : null;
    await gate?.future;
    if (failure != null) throw failure;
    return answer as T;
  }

  @override
  Future<PageResult<Instrument>> getInstruments(
    InstrumentFilter filter, {
    required int page,
    required int size,
  }) {
    listRequests.add((filter: filter, page: page, size: size));
    return _answer(() {
      final query = filter.query.trim().toLowerCase();
      final matching = [
        for (final item in instruments)
          if ((filter.marketCode ?? item.marketCode) == item.marketCode &&
              (filter.sectorId ?? item.sectorId) == item.sectorId &&
              '${item.symbol} ${item.name}'.toLowerCase().contains(query))
            item,
      ];
      return PageResult(
        content: matching.skip(page * size).take(size).toList(),
        page: page,
        totalPages: (matching.length / size).ceil(),
      );
    });
  }

  @override
  Future<Instrument> getInstrument(int id) {
    detailRequests.add(id);
    final found = instruments.where((item) => item.id == id).firstOrNull;
    return _answer(
      () => found!,
      found == null
          ? const ApiException(status: 404, message: 'Varlık bulunamadı')
          : null,
    );
  }

  @override
  Future<List<PricePoint>> getPrices(int id, {required int limit}) {
    priceRequests.add((id: id, limit: limit));
    return _answer(() => prices, pricesError);
  }
}
