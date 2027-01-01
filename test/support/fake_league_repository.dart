// P07 – Testler için sahte lig repository'si, P10 – lig başına sıralama
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/league.dart';
import 'package:borsalig_mobile/models/league_rank.dart';
import 'package:borsalig_mobile/models/league_request.dart';
import 'package:borsalig_mobile/models/league_summary.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/repositories/league_repository.dart';

import 'test_league_data.dart' as data;

const leagueNotFound = ApiException(status: 404, message: 'Lig bulunamadı');

/// Gelen istekleri kaydeder, yazma işlemlerini sahte liglere uygular.
/// [error] doluysa hata verir, [gate] doluysa test onu tamamlayana kadar
/// cevap vermez.
class FakeLeagueRepository implements ILeagueRepository {
  FakeLeagueRepository({List<League>? leagues}) : leagues = leagues ?? [];

  /// Yeniden eskiye. Listede olmayan lig 404 alır.
  List<League> leagues;
  List<LeagueRank> ranking = data.ranking;
  ApiException? error;

  /// Sadece yazma işlemlerinin ve sadece sıralamanın hatası.
  ApiException? writeError;
  ApiException? rankingError;

  /// Verilmeyen ligde [ranking] ve [rankingError] geçerlidir.
  final rankings = <int, List<LeagueRank>>{};
  final rankingErrors = <int, ApiException>{};
  Completer<void>? gate;

  /// Yazma işlemi başarılı olunca çalışır, ör. sahte portföyleri değiştirir.
  void Function()? onWritten;

  final listRequests = <({String scope, int page, int size})>[];
  final detailRequests = <int>[];
  final rankingRequests = <int>[];
  final created = <LeagueRequest>[];
  final updated = <(int, LeagueRequest)>[];
  final deleted = <int>[];
  final joined = <String>[];
  final left = <int>[];
  final removed = <(int, int)>[];

  void replace(League league) => leagues = [
    for (final item in leagues) item.id == league.id ? league : item,
  ];

  Future<T> _answer<T>(T Function() value, [ApiException? ownError]) async {
    // Cevap istek anında belirlenir: test sonradan değiştirirse eski cevap gelir.
    final failure = ownError ?? error;
    final answer = failure == null ? value() : null;
    await gate?.future;
    if (failure != null) throw failure;
    return answer as T;
  }

  Future<T> _write<T>(T Function() value, {int? id}) => _answer(() {
    final answer = value();
    onWritten?.call();
    return answer;
  }, writeError ?? (id == null || _exists(id) ? null : leagueNotFound));

  bool _exists(int id) => leagues.any((item) => item.id == id);

  League _find(int id) => leagues.firstWhere((item) => item.id == id);

  @override
  Future<PageResult<LeagueSummary>> getLeagues({
    required String scope,
    required int page,
    required int size,
  }) {
    listRequests.add((scope: scope, page: page, size: size));
    return _answer(() {
      final matching = [
        for (final item in leagues)
          if (scope == 'all' || item.myRoleCode != null) data.summaryOf(item),
      ];
      return PageResult(
        content: matching.skip(page * size).take(size).toList(),
        page: page,
        totalPages: (matching.length / size).ceil(),
      );
    });
  }

  @override
  Future<League> getLeague(int id) {
    detailRequests.add(id);
    return _answer(() => _find(id), _exists(id) ? null : leagueNotFound);
  }

  @override
  Future<List<LeagueRank>> getRanking(int id) {
    rankingRequests.add(id);
    return _answer(
      () => rankings[id] ?? ranking,
      _exists(id) ? rankingErrors[id] ?? rankingError : leagueNotFound,
    );
  }

  @override
  Future<League> createLeague(LeagueRequest request) {
    created.add(request);
    return _write(() {
      final league = data.league(
        500 + created.length,
        name: request.name,
        role: 'OWNER',
        startingBalance: request.startingBalance!,
      );
      leagues = [league, ...leagues];
      return league;
    });
  }

  @override
  Future<League> updateLeague(int id, LeagueRequest request) {
    updated.add((id, request));
    return _write(() {
      replace(data.league(id, name: request.name, role: 'OWNER'));
      return _find(id);
    }, id: id);
  }

  @override
  Future<void> deleteLeague(int id) {
    deleted.add(id);
    return _write(() {
      leagues = [
        for (final item in leagues)
          if (item.id != id) item,
      ];
    }, id: id);
  }

  /// Kod, listedeki ilk ligindir.
  @override
  Future<League> joinLeague(String inviteCode) {
    joined.add(inviteCode);
    return _write(() {
      replace(data.league(leagues.first.id, name: leagues.first.name));
      return leagues.first;
    });
  }

  @override
  Future<void> leaveLeague(int id) {
    left.add(id);
    return _write(() {
      final before = _find(id);
      replace(
        data.league(
          id,
          name: before.name,
          status: before.statusCode,
          // Başlamamış ligde üyelik kaydı silinir, süren ligde kalır.
          role: before.isPending ? null : 'MEMBER',
          leftAt: before.isPending ? null : DateTime(2027, 1, 5, 12),
        ),
      );
    }, id: id);
  }

  /// Backend gibi davet kodunu da yeniler (FR-LGE-09).
  @override
  Future<void> removeMember(int id, int userId) {
    removed.add((id, userId));
    return _write(() {
      final before = _find(id);
      replace(
        data.league(
          id,
          name: before.name,
          role: before.myRoleCode,
          inviteCode: 'YENI2345',
          markets: before.markets,
          members: [
            for (final item in before.members)
              if (item.userId != userId) item,
          ],
        ),
      );
    }, id: id);
  }
}
