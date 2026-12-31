// P05 – Varlık detayı ekranı, P06 – "Al", "Sat" ve pozisyon satırı,
// P08 – takip ve alarm bağlantıları
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/models/instrument.dart';
import 'package:borsalig_mobile/models/market.dart';
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/models/price_point.dart';
import 'package:borsalig_mobile/providers/instrument_providers.dart';
import 'package:borsalig_mobile/providers/market_providers.dart';
import 'package:borsalig_mobile/providers/permission_providers.dart';
import 'package:borsalig_mobile/providers/portfolio_providers.dart';
import 'package:borsalig_mobile/screens/markets/price_chart.dart';
import 'package:borsalig_mobile/widgets/action_bar.dart';
import 'package:borsalig_mobile/widgets/app_tabs.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/info_row.dart';
import 'package:borsalig_mobile/widgets/link_row.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/permission_gate.dart';
import 'package:borsalig_mobile/widgets/refresh_bar.dart';
import 'package:borsalig_mobile/widgets/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Bir varlığın fiyatı, piyasasının durumu ve fiyat grafiği (FR-MKT-04, 05).
class InstrumentDetailScreen extends ConsumerStatefulWidget {
  const InstrumentDetailScreen({super.key, required this.id});

  final int id;

  @override
  ConsumerState<InstrumentDetailScreen> createState() =>
      _InstrumentDetailScreenState();
}

class _InstrumentDetailScreenState
    extends ConsumerState<InstrumentDetailScreen> {
  static const _limits = [60, 240, 1000];

  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final provider = instrumentProvider(widget.id);
    final range = pricesProvider((id: widget.id, limit: _limits[_selected]));
    // Üçü de burada dinlenir: istekler birlikte başlar, birbirini beklemez.
    final value = ref.watch(provider);
    final prices = ref.watch(range);
    final markets = ref.watch(marketsProvider).value ?? const [];

    // Silinen varlığın eski fiyatı gösterilmez, hata ekranı açılır.
    final isGone = switch (value.error) {
      ApiException(status: 404) => true,
      _ => false,
    };
    return Scaffold(
      appBar: AppTopBar(
        title: value.value?.symbol ?? 'Varlık detayı',
        showBack: true,
      ),
      body: value.when(
        skipLoadingOnReload: true,
        skipLoadingOnRefresh: value.hasValue && !isGone,
        skipError: !isGone,
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(
          error: error,
          onRetry: () => ref
            ..invalidate(provider)
            ..invalidate(range),
        ),
        data: (instrument) => Column(
          children: [
            if (value.hasError) const StaleBar(),
            Expanded(
              child: _Content(
                instrument: instrument,
                market: markets
                    .where((market) => market.code == instrument.marketCode)
                    .firstOrNull,
                rangeLabels: [
                  for (final limit in _limits)
                    'Son ${Formatters.quantity(limit)} kayıt',
                ],
                selectedRange: _selected,
                onRangeChanged: (index) => setState(() => _selected = index),
                prices: prices,
                onRetryPrices: () => ref.invalidate(range),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.instrument,
    required this.market,
    required this.rangeLabels,
    required this.selectedRange,
    required this.onRangeChanged,
    required this.prices,
    required this.onRetryPrices,
  });

  final Instrument instrument;

  /// Pasif piyasa listede gelmez. O zaman durumu, saatleri ve para birimi
  /// yazılmaz.
  final Market? market;
  final List<String> rangeLabels;
  final int selectedRange;
  final ValueChanged<int> onRangeChanged;
  final AsyncValue<List<PricePoint>> prices;
  final VoidCallback onRetryPrices;

  @override
  Widget build(BuildContext context) {
    final market = this.market;
    return ActionBarBody(
      // Piyasa kapalıyken de vardır, emir kuyruğa girer.
      actions: instrument.active
          ? _OrderBar(instrumentId: instrument.id)
          : null,
      children: [
        _Header(instrument: instrument, market: market),
        AppTabs(
          labels: rangeLabels,
          selected: selectedRange,
          onChanged: onRangeChanged,
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: PriceChart.height),
            child: prices.when(
              skipLoadingOnReload: true,
              skipLoadingOnRefresh: prices.hasValue,
              skipError: true,
              loading: () => const SizedBox(
                height: PriceChart.height,
                child: LoadingView(),
              ),
              error: (error, _) =>
                  ErrorView(error: error, onRetry: onRetryPrices),
              data: (points) =>
                  PriceChart(symbol: instrument.symbol, points: points),
            ),
          ),
        ),
        _Position(instrumentId: instrument.id),
        const Divider(),
        InfoRow(
          label: 'Piyasa',
          value: market == null
              ? instrument.marketCode
              : '${market.code}, ${market.currency}',
        ),
        InfoRow(label: 'Sektör', value: instrument.sectorName),
        PermissionGate(
          permission: Permissions.watchlistManage,
          child: LinkRow(
            label: 'Takip listesine ekle',
            onTap: () => context.push(Routes.addToWatchlist(instrument.id)),
          ),
        ),
        // Pasif varlığa alarm kurulamaz, listeye eklenebilir (S15).
        if (instrument.active)
          PermissionGate(
            permission: Permissions.alertManage,
            child: LinkRow(
              label: 'Alarm kur',
              onTap: () => context.push(Routes.newAlert(instrument.id)),
            ),
          ),
        const SizedBox(height: 24),
      ],
    );
  }
}

/// "Sat" ve "Al". Yetkisi olmayanda çizilmez.
class _OrderBar extends StatelessWidget {
  const _OrderBar({required this.instrumentId});

  final int instrumentId;

  @override
  Widget build(BuildContext context) {
    void open(OrderSide side) => context.push(Routes.order(instrumentId, side));
    return PermissionGate(
      permission: Permissions.orderCreate,
      child: ActionBar(
        child: ButtonPair(
          first: OutlinedButton(
            onPressed: () => open(OrderSide.sell),
            child: const Text('Sat'),
          ),
          second: FilledButton(
            onPressed: () => open(OrderSide.buy),
            child: const Text('Al'),
          ),
        ),
      ),
    );
  }
}

/// Seçili portföyde bu varlıktan kaç adet olduğu. Yoksa hiçbir şey çizilmez.
class _Position extends ConsumerWidget {
  const _Position({required this.instrumentId});

  final int instrumentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Yetki yoksa portföy provider'larına dokunulmaz, istek atılmaz.
    if (!ref.watch(permissionsProvider).contains(Permissions.portfolioRead)) {
      return const SizedBox.shrink();
    }
    final selected = ref.watch(selectedPortfolioProvider);
    if (selected == null) return const SizedBox.shrink();
    final holding = ref
        .watch(portfolioProvider(selected.id))
        .value
        ?.holdingOf(instrumentId);
    if (holding == null) return const SizedBox.shrink();
    final styles = Theme.of(context).textTheme;
    final where = selected.isPersonal
        ? 'Kişisel portföyünde'
        : '${selected.name} portföyünde';
    return Container(
      width: double.infinity,
      color: AppColors.of(context).surfaceSoft,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Text.rich(
        TextSpan(
          style: styles.bodyLarge,
          children: [
            TextSpan(text: '$where '),
            TextSpan(
              text: '${Formatters.quantity(holding.quantity)} adet',
              style: styles.titleSmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// Üst bandın devamı: ad, büyük fiyat ve piyasanın durumu.
class _Header extends StatelessWidget {
  const _Header({required this.instrument, required this.market});

  static const _marketMaxWidth = 150.0;

  final Instrument instrument;
  final Market? market;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = AppColors.of(context);
    final market = this.market;
    final price = Formatters.price(instrument.currentPrice);
    return Container(
      color: colors.band,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Rozet adın yanına sığmazsa altına iner.
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                instrument.name,
                style: text.bodyLarge!.copyWith(color: colors.onBandSoft),
              ),
              if (!instrument.active)
                const StatusBadge(label: 'Pasif', tone: BadgeTone.gray),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                // Uzun fiyat kesilmez, sığana kadar küçülür.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    '$price ₺',
                    semanticsLabel: '$price lira',
                    style: text.displayMedium!.copyWith(color: colors.onBand),
                  ),
                ),
              ),
              if (market != null) ...[
                const SizedBox(width: 16),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _marketMaxWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${market.code} ${market.stateLabel.toLowerCase()}',
                        textAlign: TextAlign.end,
                        style: text.titleSmall!.copyWith(color: colors.onBand),
                      ),
                      Text(
                        market.hoursLabel,
                        textAlign: TextAlign.end,
                        style: text.bodySmall!.copyWith(
                          color: colors.onBandSoft,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
