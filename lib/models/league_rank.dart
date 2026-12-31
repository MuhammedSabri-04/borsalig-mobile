// P07 – Lig sıralaması modeli

/// Sıralamanın bir satırı (API'de `DtoLeagueRank`). Bütün değerleri backend
/// hesaplar, satırlar geldiği sırayla çizilir (INV-05).
class LeagueRank {
  const LeagueRank({
    required this.rank,
    required this.userId,
    required this.displayName,
    required this.totalValue,
    required this.profitLoss,
    required this.joinedAt,
  });

  factory LeagueRank.fromJson(Map<String, dynamic> json) => LeagueRank(
    rank: json['rank'] as int,
    userId: json['userId'] as int,
    displayName: json['displayName'] as String,
    totalValue: (json['totalValue'] as num).toDouble(),
    profitLoss: (json['profitLoss'] as num).toDouble(),
    joinedAt: DateTime.parse(json['joinedAt'] as String),
  );

  final int rank;
  final int userId;
  final String displayName;
  final double totalValue;
  final double profitLoss;
  final DateTime joinedAt;
}
