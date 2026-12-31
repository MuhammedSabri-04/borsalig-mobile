// P07 – Testlerde kullanılan örnek ligler ve sıralamalar
import 'package:borsalig_mobile/models/league.dart';
import 'package:borsalig_mobile/models/league_rank.dart';
import 'package:borsalig_mobile/models/league_summary.dart';

import 'test_users.dart';

/// Örnek ligin id'si, `leaguePortfolio(21)`'in ligiyle aynıdır.
const campusId = 121;

final _joinedAt = DateTime(2026, 12, 20, 21, 5);

LeagueMember member(int userId, String name, {String role = 'MEMBER'}) =>
    LeagueMember(
      userId: userId,
      displayName: name,
      roleCode: role,
      joinedAt: _joinedAt.add(Duration(minutes: userId)),
    );

/// Kurucusu Zeynep, üyeleri Elif ([investor]) ve Mert olan lig.
/// [role] ve [leftAt] isteği yapan kullanıcınındır.
League league(
  int id, {
  String name = 'Kampüs Ligi',
  String status = 'PENDING',
  String? role = 'MEMBER',
  DateTime? leftAt,
  String? inviteCode = 'KMP7X4QA',
  double startingBalance = 100000,
  List<LeagueMarket>? markets,
  List<LeagueMember>? members,
}) {
  final isOwner = role == 'OWNER';
  final everyone =
      members ??
      [
        if (!isOwner) member(9, 'Zeynep Arslan', role: 'OWNER'),
        if (role != null && leftAt == null)
          member(investor.id, investor.displayName, role: role),
        member(15, 'Mert Yıldız'),
      ];
  return League(
    id: id,
    name: name,
    statusCode: status,
    startAt: DateTime(2027, 1, 4, 10),
    endAt: DateTime(2027, 1, 29, 18),
    startingBalance: startingBalance,
    ownerId: isOwner ? investor.id : 9,
    ownerName: isOwner ? investor.displayName : 'Zeynep Arslan',
    markets:
        markets ??
        const [
          LeagueMarket(code: 'BIST', name: 'Borsa İstanbul'),
          LeagueMarket(code: 'CRYPTO', name: 'Kripto para piyasası'),
        ],
    members: everyone,
    memberCount: everyone.length,
    inviteCode: role == null || leftAt != null ? null : inviteCode,
    myRoleCode: role,
    leftAt: leftAt,
  );
}

LeagueSummary summaryOf(League league) => LeagueSummary(
  id: league.id,
  name: league.name,
  statusCode: league.statusCode,
  startAt: league.startAt,
  endAt: league.endAt,
  startingBalance: league.startingBalance,
  memberCount: league.memberCount,
  leftAt: league.leftAt,
);

LeagueRank rank(
  int rank, {
  int? userId,
  String? name,
  double totalValue = 100000,
  double profitLoss = 0,
}) => LeagueRank(
  rank: rank,
  userId: userId ?? 100 + rank,
  displayName: name ?? '$rank. oyuncu',
  totalValue: totalValue,
  profitLoss: profitLoss,
  joinedAt: _joinedAt.add(Duration(minutes: rank)),
);

/// Elif üçüncü sırada, dördüncü zararda.
final ranking = [
  rank(
    1,
    userId: 9,
    name: 'Zeynep Arslan',
    totalValue: 112450.75,
    profitLoss: 12450.75,
  ),
  rank(
    2,
    userId: 15,
    name: 'Mert Yıldız',
    totalValue: 108020,
    profitLoss: 8020,
  ),
  rank(
    3,
    userId: investor.id,
    name: investor.displayName,
    totalValue: 104285.4,
    profitLoss: 4285.4,
  ),
  rank(
    4,
    userId: 16,
    name: 'Deniz Ak',
    totalValue: 97100.5,
    profitLoss: -2899.5,
  ),
];

/// Sayfalama testleri için [count] lig, yeniden eskiye.
List<League> manyLeagues(int count) => [
  for (var id = count; id > 0; id--) league(id, name: 'Lig $id'),
];
