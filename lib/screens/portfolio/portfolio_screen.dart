// P06 – Portföy ekranı
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/models/portfolio.dart';
import 'package:borsalig_mobile/models/portfolio_summary.dart';
import 'package:borsalig_mobile/providers/portfolio_providers.dart';
import 'package:borsalig_mobile/screens/portfolio/holding_row.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/empty_state.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/portfolio_picker.dart';
import 'package:borsalig_mobile/widgets/refresh_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Seçili portföyün toplamı, özeti ve pozisyonları (FR-PRT-01…05).
class PortfolioScreen extends ConsumerStatefulWidget {
  const PortfolioScreen({super.key});

  @override
  ConsumerState<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends ConsumerState<PortfolioScreen> {
  /// Bundan alçak pencerede (yatay telefon) başlık da içerikle kayar.
  static const _fixedTitleMinHeight = 480.0;

  bool _refreshing = false;

  Future<void> _refresh(int portfolioId) async {
    setState(() => _refreshing = true);
    try {
      await Future.wait([
        ref.read(portfoliosProvider.notifier).refresh(),
        ref.read(portfolioProvider(portfolioId).notifier).refresh(),
      ]);
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final portfolios = ref.watch(portfoliosProvider);
    final selected = ref.watch(selectedPortfolioProvider);
    if (selected == null) {
      return Scaffold(
        appBar: const AppTopBar(title: 'Portföy'),
        body: portfolios.hasError && !portfolios.isLoading
            ? ErrorView(
                error: portfolios.error!,
                onRetry: () => ref.invalidate(portfoliosProvider),
              )
            : const LoadingView(),
      );
    }

    final provider = portfolioProvider(selected.id);
    final value = ref.watch(provider);
    final hasFixedTitle =
        MediaQuery.sizeOf(context).height >= _fixedTitleMinHeight;
    final content = Column(
      children: [
        if (_refreshing)
          const RefreshBar(message: 'Portföy yenileniyor')
        else if (value.hasValue && value.hasError)
          const StaleBar(),
        Expanded(
          // Flutter'ın yuvarlak göstergesi yerine kendi şeridimiz (M33).
          child: RefreshIndicator.noSpinner(
            onRefresh: () => _refresh(selected.id),
            notificationPredicate: (notification) =>
                value.hasValue &&
                defaultScrollNotificationPredicate(notification),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: _Band(
                    showTitle: !hasFixedTitle,
                    portfolios: portfolios.value ?? const [],
                    selectedId: selected.id,
                    onSelected: ref
                        .read(selectedPortfolioIdProvider.notifier)
                        .select,
                    portfolio: value.value,
                  ),
                ),
                value.when(
                  skipLoadingOnReload: true,
                  skipLoadingOnRefresh: value.hasValue,
                  skipError: true,
                  loading: () => const SliverFillRemaining(
                    hasScrollBody: false,
                    child: LoadingView(),
                  ),
                  error: (error, _) => SliverFillRemaining(
                    hasScrollBody: false,
                    child: ErrorView(
                      error: error,
                      onRetry: () => ref
                        ..invalidate(portfoliosProvider)
                        ..invalidate(provider),
                    ),
                  ),
                  data: (portfolio) =>
                      SliverList.list(children: _details(selected, portfolio)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
    if (hasFixedTitle) {
      return Scaffold(
        appBar: const AppTopBar(title: 'Portföy'),
        body: content,
      );
    }
    // Üst bant olmayınca durum çubuğunun zemini burada boyanır.
    final colors = AppColors.of(context);
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: colors.band,
        body: SafeArea(
          left: false,
          right: false,
          bottom: false,
          child: ColoredBox(
            color: Theme.of(context).colorScheme.surface,
            child: content,
          ),
        ),
      ),
    );
  }

  List<Widget> _details(PortfolioSummary summary, Portfolio portfolio) => [
    _Summary(portfolio),
    if (summary.notice case final notice?)
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        child: InfoBox(message: notice, tone: InfoTone.gray),
      ),
    _HistoryLink(onTap: () => context.push(Routes.trades)),
    if (portfolio.holdings.isEmpty)
      EmptyState(
        title: 'Henüz pozisyonun yok',
        message: "Piyasalar'dan alım yapabilirsin.",
        actions: [
          if (summary.canTrade)
            FilledButton(
              onPressed: () => context.go(Routes.markets),
              child: const Text('Piyasalara git'),
            ),
        ],
      ),
    for (final holding in portfolio.holdings)
      HoldingRow(
        holding: holding,
        onTap: () => context.push(Routes.instrument(holding.instrumentId)),
        onOrder: summary.canTrade
            ? (side) => context.push(Routes.order(holding.instrumentId, side))
            : null,
      ),
  ];
}

/// Üst bandın devamı: portföy seçici, toplam varlık ve kâr/zarar.
class _Band extends StatelessWidget {
  const _Band({
    required this.showTitle,
    required this.portfolios,
    required this.selectedId,
    required this.onSelected,
    required this.portfolio,
  });

  final bool showTitle;
  final List<PortfolioSummary> portfolios;
  final int selectedId;
  final ValueChanged<int> onSelected;

  /// Okunana kadar null. Seçici o sırada da kullanılır.
  final Portfolio? portfolio;

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    final colors = AppColors.of(context);
    final portfolio = this.portfolio;
    return Material(
      color: colors.band,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showTitle)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Text(
                'Portföy',
                style: styles.headlineMedium!.copyWith(color: colors.onBand),
              ),
            ),
          PortfolioPicker(
            portfolios: portfolios,
            selectedId: selectedId,
            onChanged: onSelected,
            onBand: true,
          ),
          if (portfolio != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Uzun tutar kesilmez, sığana kadar küçülür.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      Formatters.money(portfolio.totalValue),
                      style: styles.displayMedium!.copyWith(
                        color: colors.onBand,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  _profitLoss(portfolio.profitLoss, styles, colors),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Yeşil ve kırmızı petrol zeminde okunmaz, anlamı kelime taşır.
  Widget _profitLoss(double amount, TextTheme styles, AppColors colors) {
    final word = switch (amount) {
      > 0 => 'Kâr',
      < 0 => 'Zarar',
      _ => 'Kâr/zarar',
    };
    return Text(
      '$word ${Formatters.signedMoney(amount)}',
      style: styles.titleSmall!.copyWith(
        color: amount > 0 ? colors.accent : colors.onBand,
      ),
    );
  }
}

/// Portföyün değerleri, toplanmadan ve düzeltilmeden (B11).
class _Summary extends StatelessWidget {
  const _Summary(this.portfolio);

  final Portfolio portfolio;

  @override
  Widget build(BuildContext context) => Container(
    color: AppColors.of(context).surfaceSoft,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    child: Column(
      children: [
        _SummaryRow('Hisse değeri', portfolio.holdingsValue),
        _SummaryRow('Nakit', portfolio.cashBalance),
        _SummaryRow('Bloke', portfolio.reservedCash),
        _SummaryRow(
          'Kullanılabilir nakit',
          portfolio.availableCash,
          isStrong: true,
        ),
        _SummaryRow('Başlangıç bakiyesi', portfolio.startingBalance),
      ],
    ),
  );
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.amount, {this.isStrong = false});

  final String label;
  final double amount;
  final bool isStrong;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = isStrong
        ? theme.textTheme.titleSmall!
        : theme.textTheme.bodyLarge!;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: isStrong
                    ? style
                    : style.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
            const SizedBox(width: 12),
            Text(Formatters.money(amount), style: style),
          ],
        ),
      ),
    );
  }
}

class _HistoryLink extends StatelessWidget {
  const _HistoryLink({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text('İşlem geçmişi', style: theme.textTheme.titleSmall),
            ),
            Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
