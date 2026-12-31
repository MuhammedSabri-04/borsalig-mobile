// P07 – Lig repository implementasyonu
import 'package:borsalig_mobile/models/league.dart';
import 'package:borsalig_mobile/models/league_rank.dart';
import 'package:borsalig_mobile/models/league_request.dart';
import 'package:borsalig_mobile/models/league_summary.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/repositories/league_repository.dart';
import 'package:borsalig_mobile/services/api_client.dart';

class LeagueRepositoryImpl implements ILeagueRepository {
  LeagueRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<PageResult<LeagueSummary>> getLeagues({
    required String scope,
    required int page,
    required int size,
  }) async {
    final data = await _api.get(
      '/leagues',
      query: {'scope': scope, 'page': page, 'size': size},
    );
    return PageResult.fromJson(
      data as Map<String, dynamic>,
      LeagueSummary.fromJson,
    );
  }

  @override
  Future<League> getLeague(int id) async {
    final data = await _api.get('/leagues/$id');
    return League.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<List<LeagueRank>> getRanking(int id) async {
    final data = await _api.get('/leagues/$id/ranking');
    return [
      for (final item in data as List)
        LeagueRank.fromJson(item as Map<String, dynamic>),
    ];
  }

  @override
  Future<League> createLeague(LeagueRequest request) async {
    final data = await _api.post('/leagues', data: request.toJson());
    return League.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<League> updateLeague(int id, LeagueRequest request) async {
    final data = await _api.put('/leagues/$id', data: request.toJson());
    return League.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteLeague(int id) => _api.delete('/leagues/$id');

  @override
  Future<League> joinLeague(String inviteCode) async {
    final data = await _api.post(
      '/leagues/join',
      data: {'inviteCode': inviteCode},
    );
    return League.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<void> leaveLeague(int id) => _api.post('/leagues/$id/leave');

  @override
  Future<void> removeMember(int id, int userId) =>
      _api.delete('/leagues/$id/members/$userId');
}
