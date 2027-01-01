// P10 – Ana sayfa: lig sırası
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/models/home_leagues.dart';
import 'package:borsalig_mobile/models/league_rank.dart';
import 'package:borsalig_mobile/widgets/rank_row.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Üst bandın devamında kullanıcının sırası, bir üst ve bir alt komşusu
/// (FR-LGE-12). Ligin adı üst bantta yazar.
class LeagueRankSection extends StatelessWidget {
  const LeagueRankSection({
    super.key,
    required this.item,
    required this.ownRowKey,
  });

  final HomeLeague item;

  /// Giriş geçişi kendi satırına iner (FR-MOB-16).
  final Key ownRowKey;

  @override
  Widget build(BuildContext context) => Container(
    color: AppColors.of(context).band,
    padding: EdgeInsets.only(bottom: item.below == null ? 0 : 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (item.above case final above?) _NeighborRow(above),
        RankRow(
          key: ownRowKey,
          rank: item.me.rank,
          name: item.me.displayName,
          totalValue: item.me.totalValue,
          profitLoss: item.me.profitLoss,
          isMe: true,
          large: true,
          onTap: () => context.go(Routes.league(item.league.id)),
        ),
        if (item.below case final below?) _NeighborRow(below),
      ],
    ),
  );
}

/// Komşunun sırası, adı ve toplam varlığı. Aradaki fark hesaplanmaz.
class _NeighborRow extends StatelessWidget {
  const _NeighborRow(this.item);

  final LeagueRank item;

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    final color = AppColors.of(context).onBandSoft;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: RankRow.largeRankWidth,
              ),
              child: Text(
                '${item.rank}',
                semanticsLabel: '${item.rank}. sıra',
                style: styles.titleLarge!.copyWith(color: color),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                item.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: styles.bodyLarge!.copyWith(color: color),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              Formatters.money(item.totalValue),
              style: styles.bodyLarge!.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
