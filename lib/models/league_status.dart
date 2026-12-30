// P06 – Lig durumu
/// Ligin durumu. Backend saate göre hesaplar, mobil sadece gösterir
/// (FR-LGE-25).
enum LeagueStatus {
  pending('PENDING', 'Başlamadı'),
  active('ACTIVE', 'Devam ediyor'),
  finished('FINISHED', 'Bitti');

  const LeagueStatus(this.code, this.label);

  final String code;
  final String label;

  static LeagueStatus? fromCode(String? code) {
    for (final value in values) {
      if (value.code == code) return value;
    }
    return null;
  }
}
