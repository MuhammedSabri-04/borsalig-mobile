// P07 – Lig özeti modeli
import 'package:borsalig_mobile/models/league_status.dart';

/// Lig listesindeki bir lig (API'de `DtoLeagueSummary`).
class LeagueSummary {
  const LeagueSummary({
    required this.id,
    required this.name,
    required this.statusCode,
    required this.startAt,
    required this.endAt,
    required this.startingBalance,
    required this.memberCount,
    this.leftAt,
  });

  factory LeagueSummary.fromJson(Map<String, dynamic> json) => LeagueSummary(
    id: json['id'] as int,
    name: json['name'] as String,
    statusCode: json['status'] as String,
    startAt: DateTime.parse(json['startAt'] as String),
    endAt: DateTime.parse(json['endAt'] as String),
    startingBalance: (json['startingBalance'] as num).toDouble(),
    memberCount: json['memberCount'] as int,
    leftAt: switch (json['leftAt']) {
      final String time => DateTime.parse(time),
      _ => null,
    },
  );

  final int id;
  final String name;
  final String statusCode;
  final DateTime startAt;
  final DateTime endAt;
  final double startingBalance;

  /// Süren ligden ayrılanlar sayılmaz.
  final int memberCount;

  /// Kullanıcı süren ligden ayrıldıysa dolu.
  final DateTime? leftAt;

  LeagueStatus? get status => LeagueStatus.fromCode(statusCode);

  /// Bilinmeyen durum gelirse kodu yazılır.
  String get statusLabel => status?.label ?? statusCode;

  bool get hasLeft => leftAt != null;
}
