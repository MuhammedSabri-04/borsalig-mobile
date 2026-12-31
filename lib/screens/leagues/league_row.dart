// P07 – Lig satırı
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/models/league_summary.dart';
import 'package:borsalig_mobile/widgets/league_status_badge.dart';
import 'package:borsalig_mobile/widgets/status_badge.dart';
import 'package:flutter/material.dart';

/// Listedeki bir lig: adı, durumu, tarihleri ve üye sayısı (FR-LGE-10).
class LeagueRow extends StatelessWidget {
  const LeagueRow({super.key, required this.league, required this.onTap});

  final LeagueSummary league;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Ekran okuyucu satırı tek cümle okur.
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(league.name, style: theme.textTheme.titleLarge),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: 4,
                    children: [
                      LeagueStatusBadge(
                        status: league.status,
                        label: league.statusLabel,
                      ),
                      if (league.hasLeft)
                        const StatusBadge(label: 'Ayrıldın', tone: .gray),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${Formatters.date(league.startAt)} – '
                '${Formatters.date(league.endAt)}',
                style: theme.textTheme.bodyMedium,
              ),
              Text(
                'Başlangıç ${Formatters.money(league.startingBalance)}, '
                '${league.memberCount} üye',
                style: theme.textTheme.bodySmall!.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
