// P05 – Varlık repository implementasyonu, P13 – ekleme, düzenleme, silme
import 'package:borsalig_mobile/models/instrument.dart';
import 'package:borsalig_mobile/models/instrument_filter.dart';
import 'package:borsalig_mobile/models/instrument_request.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/models/price_point.dart';
import 'package:borsalig_mobile/repositories/instrument_repository.dart';
import 'package:borsalig_mobile/services/api_client.dart';

class InstrumentRepositoryImpl implements IInstrumentRepository {
  InstrumentRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<PageResult<Instrument>> getInstruments(
    InstrumentFilter filter, {
    required int page,
    required int size,
  }) async {
    final data = await _api.get(
      '/instruments',
      query: {
        // `?değer`: null ise anahtar hiç eklenmez.
        'market': ?filter.marketCode,
        'sector': ?filter.sectorId,
        if (filter.query.isNotEmpty) 'q': filter.query,
        if (filter.includeInactive) 'includeInactive': true,
        'page': page,
        'size': size,
      },
    );
    return PageResult.fromJson(
      data as Map<String, dynamic>,
      Instrument.fromJson,
    );
  }

  @override
  Future<Instrument> getInstrument(int id) async {
    final data = await _api.get('/instruments/$id');
    return Instrument.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<List<PricePoint>> getPrices(int id, {required int limit}) async {
    final data = await _api.get(
      '/instruments/$id/prices',
      query: {'limit': limit},
    );
    return [
      for (final item in data as List)
        PricePoint.fromJson(item as Map<String, dynamic>),
    ];
  }

  @override
  Future<Instrument> createInstrument(InstrumentCreateRequest request) async {
    final data = await _api.post('/admin/instruments', data: request.toJson());
    return Instrument.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<Instrument> updateInstrument(
    int id,
    InstrumentUpdateRequest request,
  ) async {
    final data = await _api.put(
      '/admin/instruments/$id',
      data: request.toJson(),
    );
    return Instrument.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteInstrument(int id) =>
      _api.delete('/admin/instruments/$id');
}
