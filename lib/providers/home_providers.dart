// P10 – Ana sayfa provider'ları
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/home_leagues.dart';
import 'package:borsalig_mobile/models/league_status.dart';
import 'package:borsalig_mobile/models/league_summary.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/providers/league_providers.dart';
import 'package:borsalig_mobile/providers/paged_notifier.dart';
import 'package:borsalig_mobile/providers/periodic_refresh.dart';
import 'package:borsalig_mobile/providers/permission_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ana sayfadaki bütün lig bölümlerinin verisi. Başlık, sıra ve diğer ligler
/// aynı cevaptan çizilir, birbirinden farklı an göstermez.
final homeLeaguesProvider =
    AsyncNotifierProvider.autoDispose<HomeLeaguesNotifier, HomeLeagues>(
      HomeLeaguesNotifier.new,
    );

class HomeLeaguesNotifier extends AsyncNotifier<HomeLeagues>
    with PeriodicRefresh<HomeLeagues> {
  static const interval = Duration(seconds: 60);

  /// Ana sayfada görünen en fazla lig. Her devam eden lig için ayrı bir
  /// sıralama isteği gider.
  static const count = 3;

  @override
  Future<HomeLeagues> build() {
    // Kullanıcı veya lig yetkileri değişince baştan okunur. `select` sayesinde
    // başka bir yetkinin değişmesi istek attırmaz.
    ref
      ..watch(currentUserProvider.select((user) => user?.id))
      ..watch(
        permissionsProvider.select(
          (codes) => (
            codes.contains(Permissions.leagueRead),
            codes.contains(Permissions.leagueJoin),
          ),
        ),
      );
    refreshEvery(interval);
    return fetch();
  }

  @override
  Future<HomeLeagues> fetch() async {
    final user = ref.read(currentUserProvider);
    // Oturum kapanırken veya yetki kalkarken sayfa bir kare daha dinleyebilir,
    // o sırada istek atılmaz.
    if (user == null || !user.permissions.contains(Permissions.leagueRead)) {
      return const HomeLeagues();
    }
    final repository = ref.read(leagueRepositoryProvider);
    if (!user.permissions.contains(Permissions.leagueJoin)) {
      final result = await repository.getLeagues(
        scope: LeagueScope.all.name,
        page: 0,
        size: count,
      );
      return HomeLeagues(recent: result.content);
    }
    final result = await repository.getLeagues(
      scope: LeagueScope.mine.name,
      page: 0,
      size: PagedNotifier.pageSize,
    );
    final active = result.content
        .where((item) => item.status == LeagueStatus.active && !item.hasLeft)
        .take(count);

    Future<HomeLeague?> rankOf(LeagueSummary league) async {
      try {
        final ranking = await repository.getRanking(league.id);
        return HomeLeague.of(league, ranking, user.id);
      } on ApiException catch (e) {
        // Lig o arada silinmiştir, diğerleri gösterilir.
        if (e.status == 404) return null;
        rethrow;
      }
    }

    // Sıralamalar aynı anda istenir. Biri hata alırsa hepsi alınmamış sayılır.
    final ranked = await Future.wait(active.map(rankOf));
    return HomeLeagues(active: ranked.nonNulls.toList());
  }
}
