// P05 – Varlık listesinin süzgeci

/// Arama, piyasa ve sektör. Provider'ın parametresi olduğu için içeriği aynı
/// olan iki süzgeç eşit sayılır (Java'daki `equals` ve `hashCode` gibi).
class InstrumentFilter {
  const InstrumentFilter({this.marketCode, this.sectorId, this.query = ''});

  final String? marketCode;
  final int? sectorId;
  final String query;

  InstrumentFilter withMarket(String? marketCode) => InstrumentFilter(
    marketCode: marketCode,
    sectorId: sectorId,
    query: query,
  );

  InstrumentFilter withSector(int? sectorId) => InstrumentFilter(
    marketCode: marketCode,
    sectorId: sectorId,
    query: query,
  );

  InstrumentFilter withQuery(String query) => InstrumentFilter(
    marketCode: marketCode,
    sectorId: sectorId,
    query: query,
  );

  @override
  bool operator ==(Object other) =>
      other is InstrumentFilter &&
      other.marketCode == marketCode &&
      other.sectorId == sectorId &&
      other.query == query;

  @override
  int get hashCode => Object.hash(marketCode, sectorId, query);
}
