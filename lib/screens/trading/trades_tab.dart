// P06 – İşlem geçmişi sekmesi
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/models/trade.dart';
import 'package:borsalig_mobile/providers/portfolio_providers.dart';
import 'package:borsalig_mobile/widgets/empty_state.dart';
import 'package:borsalig_mobile/widgets/paged_list_view.dart';
import 'package:borsalig_mobile/widgets/split_row.dart';
import 'package:borsalig_mobile/widgets/symbol_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Portföyün gerçekleşen alım ve satımları (FR-PRT-07).
class TradesTab extends ConsumerWidget {
  const TradesTab({super.key, required this.portfolioId, required this.header});

  final int portfolioId;

  /// Portföy seçici, "Emirler" sekmesiyle ortaktır.
  final Widget header;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = tradesProvider(portfolioId);
    final notifier = ref.watch(list.notifier);
    return PagedListView(
      value: ref.watch(list),
      header: header,
      itemBuilder: (context, trade) => _TradeRow(trade),
      onLoadMore: notifier.loadMore,
      onRefresh: notifier.reload,
      onRetry: () => ref.invalidate(list),
      refreshMessage: 'İşlemler yenileniyor',
      staleMessage: 'İşlemler güncellenemiyor',
      empty: EmptyState(
        title: 'Henüz gerçekleşen işlem yok',
        message: 'Gerçekleşen alım ve satımların burada listelenir.',
      ),
    );
  }
}

class _TradeRow extends StatelessWidget {
  const _TradeRow(this.trade);

  final Trade trade;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final soft = theme.textTheme.bodySmall!.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SplitRow(
        left: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SymbolLine(
              symbol: trade.symbol,
              text:
                  '${trade.sideLabel}, '
                  '${Formatters.quantity(trade.quantity)} adet',
            ),
            Text(Formatters.dateTime(trade.executedAt), style: soft),
          ],
        ),
        right: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${Formatters.price(trade.price)} ₺',
              style: theme.textTheme.titleSmall,
            ),
            Text(
              'Komisyon ${Formatters.money(trade.commission)}',
              textAlign: TextAlign.end,
              style: soft,
            ),
          ],
        ),
      ),
    );
  }
}
