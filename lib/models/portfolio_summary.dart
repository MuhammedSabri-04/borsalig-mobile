// P06 – Portföy özeti modeli
import 'package:borsalig_mobile/models/league_status.dart';

/// Portföy seçicideki bir portföy (API'de `DtoPortfolioSummary`).
///
/// Lig durumunu sadece bu sınıf yorumlar. Ekranlar [statusLabel], [canTrade]
/// ve [notice]'i okur.
class PortfolioSummary {
  const PortfolioSummary({
    required this.id,
    required this.totalValue,
    this.leagueId,
    this.leagueName,
    this.leagueStatusCode,
    this.leftAt,
  });

  factory PortfolioSummary.fromJson(Map<String, dynamic> json) =>
      PortfolioSummary(
        id: json['id'] as int,
        totalValue: (json['totalValue'] as num).toDouble(),
        leagueId: json['leagueId'] as int?,
        leagueName: json['leagueName'] as String?,
        leagueStatusCode: json['leagueStatus'] as String?,
        leftAt: switch (json['leftAt']) {
          final String time => DateTime.parse(time),
          _ => null,
        },
      );

  final int id;
  final double totalValue;

  /// Kişisel portföyde lig alanlarının hepsi boştur.
  final int? leagueId;
  final String? leagueName;
  final String? leagueStatusCode;

  /// Kullanıcı süren ligden ayrıldıysa dolu.
  final DateTime? leftAt;

  bool get isPersonal => leagueId == null;

  LeagueStatus? get _leagueStatus => LeagueStatus.fromCode(leagueStatusCode);

  String get name =>
      isPersonal ? 'Kişisel portföy' : leagueName ?? 'Lig portföyü';

  /// Kişisel portföyde null.
  String? get statusLabel => isPersonal
      ? null
      : leftAt != null
      ? 'Ayrıldın'
      : _leagueStatus?.label ?? leagueStatusCode;

  /// Bu portföyle emir verilebilir mi (FR-PRT-02)?
  bool get canTrade =>
      isPersonal || (_leagueStatus == LeagueStatus.active && leftAt == null);

  /// Emir verilemeyen portföyün açıklaması. Verilebiliyorsa null.
  String? get notice {
    if (canTrade) return null;
    const noOrders = 'Bu portföyle emir verilemez.';
    if (leftAt != null) return '$noOrders Bu ligden ayrıldın.';
    return switch (_leagueStatus) {
      LeagueStatus.pending => '$noOrders Lig henüz başlamadı.',
      LeagueStatus.finished =>
        'Bu lig bitti. Portföy değeri güncel fiyatla değişir, '
            'lig sonucun sıralamada sabittir.',
      _ => noOrders,
    };
  }
}
