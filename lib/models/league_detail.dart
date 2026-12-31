// P07 – Lig ve sıralaması
import 'package:borsalig_mobile/models/league.dart';
import 'package:borsalig_mobile/models/league_rank.dart';

/// Lig ekranının verisi. Lig ve sıralaması birlikte okunur, çünkü sıralama
/// cevabında ligin durumu yoktur (FR-LGE-13).
class LeagueDetail {
  const LeagueDetail({
    required this.league,
    required this.ranking,
    required this.resultsReady,
  });

  final League league;
  final List<LeagueRank> ranking;

  /// Biten ligin sıralaması kesinleşti mi? Backend'in bitiş görevi durumdan
  /// birkaç saniye sonra çalışabilir ve cevap bunu söylemez (FR-LGE-16).
  final bool resultsReady;

  /// Biten ligde kazanan. Ayrı bir alan gelmez, sırası 1 olan üyedir.
  LeagueRank? get winner => ranking.where((item) => item.rank == 1).firstOrNull;
}
