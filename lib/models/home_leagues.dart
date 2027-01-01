// P10 – Ana sayfanın lig verisi
import 'package:borsalig_mobile/models/league_rank.dart';
import 'package:borsalig_mobile/models/league_summary.dart';

/// Ana sayfadaki lig bölümlerinin verisi. API'de karşılığı yoktur, lig
/// listesinden ve sıralamalardan toplanır.
class HomeLeagues {
  const HomeLeagues({this.active = const [], this.recent = const []});

  /// Kullanıcının devam eden ligleri, en fazla 3.
  final List<HomeLeague> active;

  /// Lige katılamayan kullanıcıya en yeni 3 lig. Katılabilende boştur.
  final List<LeagueSummary> recent;
}

/// Devam eden bir lig ve kullanıcının sıralamadaki yeri.
class HomeLeague {
  const HomeLeague({
    required this.league,
    required this.me,
    this.above,
    this.below,
  });

  /// Sıralamada [userId] yoksa null: kullanıcı o arada ligden çıkarılmıştır.
  static HomeLeague? of(
    LeagueSummary league,
    List<LeagueRank> ranking,
    int userId,
  ) {
    final index = ranking.indexWhere((item) => item.userId == userId);
    if (index < 0) return null;
    return HomeLeague(
      league: league,
      me: ranking[index],
      above: index == 0 ? null : ranking[index - 1],
      below: index == ranking.length - 1 ? null : ranking[index + 1],
    );
  }

  final LeagueSummary league;
  final LeagueRank me;

  /// Listedeki bir önceki ve bir sonraki satır. Birincinin üstünde, sonuncunun
  /// altında kimse yoktur.
  final LeagueRank? above;
  final LeagueRank? below;
}
