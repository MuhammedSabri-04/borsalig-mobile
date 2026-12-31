// P07 – Lig repository arayüzü
import 'package:borsalig_mobile/models/league.dart';
import 'package:borsalig_mobile/models/league_rank.dart';
import 'package:borsalig_mobile/models/league_request.dart';
import 'package:borsalig_mobile/models/league_summary.dart';
import 'package:borsalig_mobile/models/page_result.dart';

abstract interface class ILeagueRepository {
  /// Yeniden eskiye. [scope] `mine` veya `all`.
  Future<PageResult<LeagueSummary>> getLeagues({
    required String scope,
    required int page,
    required int size,
  });

  Future<League> getLeague(int id);

  /// Sayfasız, backend'in sırasıyla.
  Future<List<LeagueRank>> getRanking(int id);

  Future<League> createLeague(LeagueRequest request);

  Future<League> updateLeague(int id, LeagueRequest request);

  Future<void> deleteLeague(int id);

  Future<League> joinLeague(String inviteCode);

  Future<void> leaveLeague(int id);

  Future<void> removeMember(int id, int userId);
}
