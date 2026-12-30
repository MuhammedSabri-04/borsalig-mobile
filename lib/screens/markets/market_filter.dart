// P05 – Piyasa ve sektör süzgeci
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/models/instrument_filter.dart';
import 'package:borsalig_mobile/models/market.dart';
import 'package:borsalig_mobile/models/sector.dart';
import 'package:borsalig_mobile/providers/market_providers.dart';
import 'package:borsalig_mobile/widgets/equal_columns.dart';
import 'package:borsalig_mobile/widgets/select_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Piyasalar listesinin üstündeki süzgeçler. Seçimi kendisi tutmaz, ekrana
/// bildirir.
class MarketFilter extends ConsumerWidget {
  const MarketFilter({
    super.key,
    required this.filter,
    required this.onChanged,
  });

  final InstrumentFilter filter;
  final ValueChanged<InstrumentFilter> onChanged;

  /// İlk yüklemesi hata alan süzgeçleri yeniden ister.
  static void retryFailed(WidgetRef ref) {
    if (_failed(ref.read(marketsProvider))) ref.invalidate(marketsProvider);
    if (_failed(ref.read(sectorsProvider))) ref.invalidate(sectorsProvider);
  }

  static bool _failed(AsyncValue<Object> value) =>
      value.hasError && !value.hasValue && !value.isLoading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final markets = ref.watch(marketsProvider);
    final sectors = ref.watch(sectorsProvider);
    final selected = markets.value
        ?.where((market) => market.code == filter.marketCode)
        .firstOrNull;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Cevap gelene kadar "Tümü" ve "Tüm sektörler" tek başına görünür.
        if (!_failed(markets))
          _MarketStrip(
            markets: markets.value ?? const [],
            selectedCode: filter.marketCode,
            onSelected: (code) => onChanged(filter.withMarket(code)),
          ),
        if (selected != null) _MarketHours(market: selected),
        if (!_failed(sectors))
          SelectMenu<int?>(
            label: 'Sektör',
            options: [
              const SelectOption(null, 'Tüm sektörler'),
              for (final Sector(:id, :name) in sectors.value ?? const [])
                SelectOption(id, name),
            ],
            selected: filter.sectorId,
            onChanged: (id) => onChanged(filter.withSector(id)),
          ),
        if (_failed(markets) || _failed(sectors))
          _FilterError(onRetry: () => retryFailed(ref)),
        const Divider(),
      ],
    );
  }
}

class _MarketStrip extends StatelessWidget {
  const _MarketStrip({
    required this.markets,
    required this.selectedCode,
    required this.onSelected,
  });

  final List<Market> markets;
  final String? selectedCode;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
    ),
    child: EqualColumns(
      minColumnWidth: 72,
      children: [
        _MarketColumn(
          label: 'Tümü',
          selected: selectedCode == null,
          onTap: () => onSelected(null),
        ),
        for (final market in markets)
          _MarketColumn(
            label: market.code,
            market: market,
            selected: market.code == selectedCode,
            onTap: () => onSelected(market.code),
          ),
      ],
    ),
  );
}

class _MarketColumn extends StatelessWidget {
  const _MarketColumn({
    required this.label,
    required this.selected,
    required this.onTap,
    this.market,
  });

  final String label;
  final Market? market;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final market = this.market;
    final isOpen = market != null && market.active && market.isOpen;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? scheme.primary : Colors.transparent,
                width: 4,
              ),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                maxLines: 1,
                softWrap: false,
                style:
                    (selected
                            ? theme.textTheme.titleSmall!
                            : theme.textTheme.bodyLarge!)
                        .copyWith(color: selected ? scheme.primary : null),
              ),
              if (market != null)
                Text(
                  market.stateLabel,
                  maxLines: 1,
                  softWrap: false,
                  style: theme.textTheme.labelSmall!.copyWith(
                    color: isOpen
                        ? AppColors.of(context).profit
                        : scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MarketHours extends StatelessWidget {
  const _MarketHours({required this.market});

  final Market market;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Text(
        '${market.name}: ${market.hoursLabel}',
        style: theme.textTheme.bodySmall!.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _FilterError extends StatelessWidget {
  const _FilterError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 8, 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Süzgeç okunamadı',
              style: theme.textTheme.bodyMedium!.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Tekrar dene')),
        ],
      ),
    );
  }
}
