// P05 – Varlık listesinin süzgeci, P13 – pasif varlıklar

/// Arama, piyasa ve sektör. Provider'ın parametresi olduğu için içeriği aynı
/// olan iki süzgeç eşit sayılır (Java'daki `equals` ve `hashCode` gibi).
class InstrumentFilter {
  const InstrumentFilter({
    this.marketCode,
    this.sectorId,
    this.query = '',
    this.includeInactive = false,
  });

  final String? marketCode;
  final int? sectorId;
  final String query;

  /// Yönetim listesi pasif varlıkları da ister. Backend onları sadece
  /// düzenleyebilen veya silebilen kullanıcıya verir.
  final bool includeInactive;

  InstrumentFilter withMarket(String? marketCode) => InstrumentFilter(
    marketCode: marketCode,
    sectorId: sectorId,
    query: query,
    includeInactive: includeInactive,
  );

  InstrumentFilter withSector(int? sectorId) => InstrumentFilter(
    marketCode: marketCode,
    sectorId: sectorId,
    query: query,
    includeInactive: includeInactive,
  );

  InstrumentFilter withQuery(String query) => InstrumentFilter(
    marketCode: marketCode,
    sectorId: sectorId,
    query: query,
    includeInactive: includeInactive,
  );

  @override
  bool operator ==(Object other) =>
      other is InstrumentFilter &&
      other.marketCode == marketCode &&
      other.sectorId == sectorId &&
      other.query == query &&
      other.includeInactive == includeInactive;

  @override
  int get hashCode => Object.hash(marketCode, sectorId, query, includeInactive);
}
