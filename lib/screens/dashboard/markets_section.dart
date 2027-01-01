// P10 – Ana sayfa: piyasalar
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/models/market.dart';
import 'package:borsalig_mobile/providers/market_providers.dart';
import 'package:borsalig_mobile/screens/dashboard/home_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Piyasaların saatleri ve şu anki durumu (FR-MKT-01).
class MarketsSection extends ConsumerWidget {
  const MarketsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => HomeSection(
    title: 'Piyasalar',
    link: HomeLink('Varlıkları gör', () => context.go(Routes.markets)),
    value: ref.watch(marketsProvider),
    onRetry: () => ref.invalidate(marketsProvider),
    builder: (markets) => Column(children: [...markets.map(_MarketRow.new)]),
  );
}

class _MarketRow extends StatelessWidget {
  const _MarketRow(this.market);

  final Market market;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return MergeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(market.code, style: theme.textTheme.titleSmall),
            ),
            const SizedBox(width: 12),
            Text(
              market.shortHoursLabel,
              style: theme.textTheme.bodyMedium!.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 16),
            // Durumlar alt alta hizalı durur.
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 52),
              child: Text(
                market.stateLabel,
                textAlign: TextAlign.end,
                style: theme.textTheme.titleSmall!.copyWith(
                  color: market.active && market.isOpen
                      ? AppColors.of(context).profit
                      : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
