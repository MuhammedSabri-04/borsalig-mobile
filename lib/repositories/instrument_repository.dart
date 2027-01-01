// P05 – Varlık repository arayüzü, P13 – ekleme, düzenleme, silme
import 'package:borsalig_mobile/models/instrument.dart';
import 'package:borsalig_mobile/models/instrument_filter.dart';
import 'package:borsalig_mobile/models/instrument_request.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/models/price_point.dart';

abstract interface class IInstrumentRepository {
  Future<PageResult<Instrument>> getInstruments(
    InstrumentFilter filter, {
    required int page,
    required int size,
  });

  Future<Instrument> getInstrument(int id);

  /// Son [limit] fiyat kaydı, eskiden yeniye.
  Future<List<PricePoint>> getPrices(int id, {required int limit});

  Future<Instrument> createInstrument(InstrumentCreateRequest request);

  Future<Instrument> updateInstrument(int id, InstrumentUpdateRequest request);

  /// Emri, pozisyonu, alarmı veya izleme kaydı olan varlıkta 422.
  Future<void> deleteInstrument(int id);
}
