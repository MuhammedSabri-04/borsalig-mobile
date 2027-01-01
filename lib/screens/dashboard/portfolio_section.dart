// P10 – Ana sayfa: kişisel portföy
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/models/portfolio.dart';
import 'package:borsalig_mobile/providers/portfolio_providers.dart';
import 'package:borsalig_mobile/providers/welcome_provider.dart';
import 'package:borsalig_mobile/screens/dashboard/home_section.dart';
import 'package:borsalig_mobile/widgets/profit_loss_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Kişisel portföyün özeti (FR-PRT-02, 03). Kâr/zarar ve nakit listede yoktur,
/// portföyün kendisi de okunur.
class PortfolioSection extends ConsumerWidget {
  const PortfolioSection({super.key, required this.personalId});

  /// Portföy listesi okunana kadar null.
  final int? personalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = personalId;
    final list = ref.watch(portfoliosProvider);
    final AsyncValue<Portfolio> value = id != null
        ? ref.watch(portfolioProvider(id))
        : list.hasError && !list.isLoading
        ? AsyncError(list.error!, list.stackTrace!)
        : const AsyncLoading();
    return HomeSection(
      // Giriş geçişi buraya ancak portföy okunduysa iner (FR-MOB-16).
      key: value.hasValue ? ref.watch(welcomeAnchorsProvider).portfolio : null,
      title: 'Kişisel portföy',
      link: HomeLink('Portföye git', () {
        // Seçilmezse en son bakılan lig portföyü açılırdı.
        if (id != null) {
          ref.read(selectedPortfolioIdProvider.notifier).select(id);
        }
        context.go(Routes.portfolio);
      }),
      value: value,
      onRetry: () => ref.invalidate(
        id == null ? portfoliosProvider : portfolioProvider(id),
      ),
      builder: _Summary.new,
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary(this.portfolio);

  final Portfolio portfolio;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final styles = theme.textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Uzun tutar kesilmez, sığana kadar küçülür.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              Formatters.money(portfolio.totalValue),
              style: styles.displayMedium,
            ),
          ),
          const SizedBox(height: 4),
          ProfitLossText(
            amount: portfolio.profitLoss,
            withWord: true,
            style: styles.titleSmall,
          ),
          const SizedBox(height: 12),
          MergeSemantics(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Kullanılabilir nakit',
                    style: styles.bodyLarge!.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  Formatters.money(portfolio.availableCash),
                  style: styles.titleSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
