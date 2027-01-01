// P05 – Testler için sahte varlık repository'si, P13 – yazma işlemleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/instrument.dart';
import 'package:borsalig_mobile/models/instrument_filter.dart';
import 'package:borsalig_mobile/models/instrument_request.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/models/price_point.dart';
import 'package:borsalig_mobile/repositories/instrument_repository.dart';

import 'test_market_data.dart' as data;

const symbolTaken = ApiException(
  status: 409,
  code: '1003',
  message: 'Bu sembol kayıtlı',
);

const instrumentInUse = ApiException(
  status: 422,
  code: '1004',
  message:
      'Emri, pozisyonu, alarmı veya izleme kaydı olan varlık silinemez, '
      'pasifleştirebilirsiniz',
);

/// Gelen istekleri kaydeder, süzgeci ve sayfayı backend gibi uygular, yazma
/// işlemlerini sahte varlıklara uygular. [error] doluysa hata verir, [gate] doluysa test onu tamamlayana kadar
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

  /// Sadece yazma işlemlerinin hatası.
  ApiException? writeError;
  Completer<void>? gate;

  /// Sadece yazma işlemlerini bekletir.
  Completer<void>? writeGate;

  final listRequests = <({InstrumentFilter filter, int page, int size})>[];
  final detailRequests = <int>[];
  final priceRequests = <({int id, int limit})>[];
  final created = <InstrumentCreateRequest>[];
  final updates = <(int, InstrumentUpdateRequest)>[];
  final deletedIds = <int>[];

  void setPrice(int id, double price) => instruments = [
    for (final item in instruments)
      item.id == id ? data.withPrice(item, price) : item,
  ];

  Future<T> _answer<T>(
    T Function() value, [
    ApiException? ownError,
    Completer<void>? ownGate,
  ]) async {
    // Cevap istek anında belirlenir: test sonradan değiştirirse eski cevap gelir.
    final failure = ownError ?? error;
    final answer = failure == null ? value() : null;
    await (ownGate ?? gate)?.future;
    if (failure != null) throw failure;
    return answer as T;
  }

  Future<T> _write<T>(T Function() value, [int? id]) {
    final isMissing = id != null && !instruments.any((item) => item.id == id);
    return _answer(
      value,
      writeError ??
          (isMissing
              ? const ApiException(status: 404, message: 'Varlık bulunamadı')
              : null),
      writeGate,
    );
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
          if ((item.active || filter.includeInactive) &&
              (filter.marketCode ?? item.marketCode) == item.marketCode &&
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

  @override
  Future<Instrument> createInstrument(InstrumentCreateRequest request) {
    created.add(request);
    return _write(() {
      final item = data.instrument(
        500 + created.length,
        request.symbol,
        name: request.name,
        sectorId: request.sectorId,
        price: request.initialPrice,
      );
      instruments = [...instruments, item];
      return item;
    });
  }

  @override
  Future<Instrument> updateInstrument(int id, InstrumentUpdateRequest request) {
    updates.add((id, request));
    return _write(() {
      final old = instruments.firstWhere((item) => item.id == id);
      final item = data.instrument(
        id,
        old.symbol,
        name: request.name,
        marketCode: old.marketCode,
        sectorId: request.sectorId,
        sectorName: old.sectorName,
        price: old.currentPrice,
        active: request.active,
      );
      instruments = [
        for (final other in instruments) other.id == id ? item : other,
      ];
      return item;
    }, id);
  }

  @override
  Future<void> deleteInstrument(int id) {
    deletedIds.add(id);
    return _write(
      () => instruments = [
        for (final item in instruments)
          if (item.id != id) item,
      ],
      id,
    );
  }
}
