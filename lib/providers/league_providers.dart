// P07 – Lig provider'ları
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/league.dart';
import 'package:borsalig_mobile/models/league_detail.dart';
import 'package:borsalig_mobile/models/league_rank.dart';
import 'package:borsalig_mobile/models/league_request.dart';
import 'package:borsalig_mobile/models/league_summary.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/providers/order_providers.dart';
import 'package:borsalig_mobile/providers/paged_notifier.dart';
import 'package:borsalig_mobile/providers/periodic_refresh.dart';
import 'package:borsalig_mobile/providers/portfolio_providers.dart';
import 'package:borsalig_mobile/providers/settings_providers.dart';
import 'package:borsalig_mobile/repositories/impl/league_repository_impl.dart';
import 'package:borsalig_mobile/repositories/league_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final leagueRepositoryProvider = Provider<ILeagueRepository>(
  (ref) => LeagueRepositoryImpl(ref.watch(apiClientProvider)),
);

/// Listenin kapsamı. Adı, istekteki `scope` değeridir.
enum LeagueScope { mine, all }

final leaguesProvider = AsyncNotifierProvider.autoDispose
    .family<LeaguesNotifier, PagedState<LeagueSummary>, LeagueScope>(
      LeaguesNotifier.new,
    );

class LeaguesNotifier extends PagedNotifier<LeagueSummary> {
  LeaguesNotifier(this.scope);

  final LeagueScope scope;

  @override
  Future<PageResult<LeagueSummary>> fetchPage(int page, int size) => ref
      .read(leagueRepositoryProvider)
      .getLeagues(scope: scope.name, page: page, size: size);

  @override
  Object idOf(LeagueSummary item) => item.id;
}

final leagueDetailProvider = AsyncNotifierProvider.autoDispose
    .family<LeagueDetailNotifier, LeagueDetail, int>(LeagueDetailNotifier.new);

/// Lig ve sıralaması. Sadece süren lig periyodik okunur (FR-LGE-13).
class LeagueDetailNotifier extends AsyncNotifier<LeagueDetail>
    with PeriodicRefresh<LeagueDetail> {
  LeagueDetailNotifier(this.id);

  /// Backend'in bitiş görevine tanınan süre. Görev ligin durumundan birkaç
  /// saniye sonra çalışabilir, o arada sıralama daha kesin değildir.
  static const settleTime = Duration(seconds: 10);

  final int id;

  Timer? _settleTimer;
  var _isSettled = false;

  @override
  Future<LeagueDetail> build() {
    // Yeniden okumada nesne aynı kalır, sadece `build` yine çalışır: bekleme
    // baştan başlar.
    _isSettled = false;
    ref.onDispose(() {
      _settleTimer?.cancel();
      _settleTimer = null;
    });
    refreshEvery(Duration(seconds: ref.watch(refreshSecondsProvider)));
    return fetch();
  }

  @override
  bool get shouldPoll {
    final now = state.value;
    if (now == null) return false;
    return now.league.isActive ||
        now.league.isFinished && !now.resultsReady && _isSettled;
  }

  @override
  Future<LeagueDetail> fetch() async {
    // Süre dolmadan yola çıkan okuma kesin sonuç sayılmaz.
    final isFinalRead = _isSettled;
    final repository = ref.read(leagueRepositoryProvider);
    // `Future.wait` iki isteği aynı anda atar, ikisi de gelince döner.
    // Biri hata alırsa ikisi de alınmamış sayılır.
    final [league as League, ranking as List<LeagueRank>] = await Future.wait([
      repository.getLeague(id),
      repository.getRanking(id),
    ]);
    // Önceki veri yoksa ekran bitmiş lige açılmıştır. Varsa ve sonuç daha kesin
    // değilse lig ekran açıkken bitmiştir.
    final before = ref.mounted ? state.value : null;
    final resultsReady =
        league.isFinished &&
        (before == null || before.resultsReady || isFinalRead);
    if (ref.mounted && league.isFinished && !resultsReady) {
      _settleTimer ??= Timer(settleTime, () => _isSettled = true);
    }
    return LeagueDetail(
      league: league,
      ranking: ranking,
      resultsReady: resultsReady,
    );
  }
}

/// Lige yazan işlemler. Ekran kapansa da istek ve sonrasındaki yenileme
/// tamamlansın diye uygulamanın ömründedir (`orderActionsProvider` gibi).
final leagueActionsProvider = Provider<LeagueActions>(LeagueActions.new);

/// Her işlem isteği bir kez gönderir, cevap gelmezse yinelemez (M27). Neyin
/// yeniden okunduğu league.md bölüm 5'teki tablodur.
class LeagueActions {
  LeagueActions(this._ref);

  final Ref _ref;

  ILeagueRepository get _repository => _ref.read(leagueRepositoryProvider);

  /// Yeni ligin id'si.
  Future<int> create(LeagueRequest request) async {
    final league = await _send(() => _repository.createLeague(request));
    _ref.invalidate(portfoliosProvider);
    return league.id;
  }

  /// Katılınan ligin id'si.
  Future<int> join(String inviteCode) async {
    final league = await _send(() => _repository.joinLeague(inviteCode));
    _ref.invalidate(portfoliosProvider);
    return league.id;
  }

  Future<void> update(int id, LeagueRequest request) async {
    await _send(() => _repository.updateLeague(id, request), id: id);
    _ref
      ..invalidate(leagueDetailProvider(id))
      ..invalidate(portfoliosProvider);
  }

  Future<void> removeMember(int id, int userId) async {
    await _send(() => _repository.removeMember(id, userId), id: id);
    _ref.invalidate(leagueDetailProvider(id));
  }

  /// Detay yeniden okunmaz, artık olmayan lig 404 verirdi.
  Future<void> delete(int id) async {
    await _send(() => _repository.deleteLeague(id), id: id);
    _ref.invalidate(portfoliosProvider);
  }

  /// Başlamamış ligde üyelik ve portföy silinir, süren ligde kalır.
  Future<void> leave(League league) async {
    await _send(() => _repository.leaveLeague(league.id), id: league.id);
    _ref.invalidate(portfoliosProvider);
    if (league.isPending) return;
    _ref
      ..invalidate(leagueDetailProvider(league.id))
      ..invalidate(portfolioProvider)
      ..invalidate(ordersProvider);
  }

  /// Lig listeleri her sonuçta yeniden okunur. Hatada detay da okunur: lig bu
  /// arada başlamış olabilir. 400 form hatasıdır, hiçbir şey değişmemiştir.
  Future<T> _send<T>(Future<T> Function() request, {int? id}) async {
    try {
      final answer = await request();
      _ref.invalidate(leaguesProvider);
      return answer;
    } on ApiException catch (e) {
      if (e.status != 400) {
        _ref.invalidate(leaguesProvider);
        if (id != null) _ref.invalidate(leagueDetailProvider(id));
      }
      rethrow;
    }
  }
}
