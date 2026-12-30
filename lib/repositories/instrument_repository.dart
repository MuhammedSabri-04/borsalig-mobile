// P05 – Varlık repository arayüzü
import 'package:borsalig_mobile/models/instrument.dart';
import 'package:borsalig_mobile/models/instrument_filter.dart';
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
}
