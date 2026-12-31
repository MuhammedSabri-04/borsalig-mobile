// P07 – Lig detayının "Sıralama" sekmesi
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/models/league_detail.dart';
import 'package:borsalig_mobile/models/league_rank.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/rank_row.dart';
import 'package:flutter/material.dart';

/// Üyeler backend'in sırasıyla (FR-LGE-12). Üstünde ligin durumuna göre bir
/// açıklama veya kazanan bulunur. Kaydırma alanının parçasıdır (sliver).
class LeagueRankingTab extends StatelessWidget {
  const LeagueRankingTab({super.key, required this.detail, required this.myId});

  final LeagueDetail detail;

  /// Giriş yapan kullanıcı. Kendi satırı addan değil bundan bulunur.
  final int? myId;

  @override
  Widget build(BuildContext context) {
    final LeagueDetail(:league, :ranking) = detail;
    final header = league.isPending
        ? const _Note('Lig henüz başlamadı, sıralama katılım sırasına göre')
        : !league.isFinished
        ? null
        : detail.resultsReady
        ? _Results(winner: detail.winner, myId: myId)
        : const _Note('Lig bitti. Sonuçlar hesaplanıyor');
    return SliverMainAxisGroup(
      slivers: [
        if (header != null) SliverToBoxAdapter(child: header),
        SliverList.builder(
          itemCount: ranking.length,
          itemBuilder: (context, index) {
            final item = ranking[index];
            return RankRow(
              rank: item.rank,
              name: item.displayName,
              totalValue: item.totalValue,
              profitLoss: item.profitLoss,
              isMe: item.userId == myId,
              medal: true,
            );
          },
        ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
    child: InfoBox(message: message, tone: InfoTone.gray),
  );
}

/// Biten lig: petrol zeminde kazanan ve altında sonucun sabit olduğu.
class _Results extends StatelessWidget {
  const _Results({required this.winner, required this.myId});

  final LeagueRank? winner;
  final int? myId;

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    final colors = AppColors.of(context);
    final winner = this.winner;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (winner != null)
          Container(
            color: colors.band,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: MergeSemantics(
              child: Row(
                children: [
                  Icon(
                    Icons.emoji_events_outlined,
                    size: 40,
                    color: colors.medalColor(1),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kazanan',
                          style: styles.bodyMedium!.copyWith(
                            color: colors.onBandSoft,
                          ),
                        ),
                        Text(
                          winner.displayName,
                          style: styles.headlineMedium!.copyWith(
                            color: colors.onBand,
                          ),
                        ),
                        Text(
                          Formatters.money(winner.totalValue),
                          style: styles.titleMedium!.copyWith(
                            color: colors.onBand,
                          ),
                        ),
                        if (winner.userId == myId)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              'Tebrikler, ligi kazandın!',
                              style: styles.titleSmall!.copyWith(
                                color: colors.accent,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        const _Note('Sıralama bitiş anındaki değerlerle sabitlendi.'),
      ],
    );
  }
}
