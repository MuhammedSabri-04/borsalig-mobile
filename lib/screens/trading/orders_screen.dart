// P06 – Emirlerim ekranı
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/order_providers.dart';
import 'package:borsalig_mobile/providers/portfolio_providers.dart';
import 'package:borsalig_mobile/screens/trading/order_row.dart';
import 'package:borsalig_mobile/screens/trading/trades_tab.dart';
import 'package:borsalig_mobile/widgets/app_tabs.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/confirm_dialog.dart';
import 'package:borsalig_mobile/widgets/empty_state.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/paged_list_view.dart';
import 'package:borsalig_mobile/widgets/portfolio_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Seçili portföyün emirleri ve gerçekleşen işlemleri.
class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key, this.showTrades = false});

  /// "İşlemler" sekmesiyle açılır.
  final bool showTrades;

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  late int _tab = widget.showTrades ? 1 : 0;

  /// Sekme değişince de kalır. Null: bütün durumlar.
  OrderStatus? _status;

  @override
  Widget build(BuildContext context) {
    final portfolios = ref.watch(portfoliosProvider);
    final selected = ref.watch(selectedPortfolioProvider);
    final picker = Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: PortfolioPicker(
        portfolios: portfolios.value ?? const [],
        selectedId: selected?.id,
        onChanged: ref.read(selectedPortfolioIdProvider.notifier).select,
      ),
    );
    return Scaffold(
      appBar: AppTopBar(
        title: 'Emirlerim',
        showBack: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: AppTabs(
            labels: const ['Emirler', 'İşlemler'],
            selected: _tab,
            onBand: true,
            onChanged: (index) => setState(() => _tab = index),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: selected == null
            ? portfolios.hasError && !portfolios.isLoading
                  ? ErrorView(
                      error: portfolios.error!,
                      onRetry: () => ref.invalidate(portfoliosProvider),
                    )
                  : const LoadingView(skeleton: 8)
            : _tab == 1
            ? TradesTab(portfolioId: selected.id, header: picker)
            : _OrdersTab(
                portfolioId: selected.id,
                status: _status,
                onStatusChanged: (status) => setState(() => _status = status),
                header: picker,
              ),
      ),
    );
  }
}

class _OrdersTab extends ConsumerStatefulWidget {
  const _OrdersTab({
    required this.portfolioId,
    required this.status,
    required this.onStatusChanged,
    required this.header,
  });

  final int portfolioId;
  final OrderStatus? status;
  final ValueChanged<OrderStatus?> onStatusChanged;
  final Widget header;

  @override
  ConsumerState<_OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends ConsumerState<_OrdersTab> {
  /// İptal cevabı beklenen emirler.
  final _cancelling = <int>{};

  Future<void> _cancel(Order order, OrdersNotifier notifier) async {
    // Beklerken ekran kapanabilir, mesaj yine de gösterilir.
    final messages = ref.read(messageProvider.notifier);
    final confirmed = await showConfirmDialog(
      context,
      title: 'Emir iptal edilsin mi?',
      message:
          'Emir iptal edilir, bloke '
          '${order.side == OrderSide.sell ? 'adet' : 'tutar'} '
          'serbest kalır.',
      confirmLabel: 'Emri iptal et',
      danger: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _cancelling.add(order.id));
    try {
      await notifier.cancel(order.id);
      messages.show('İptal edildi');
    } on ApiException catch (e) {
      if (!e.handledBySession) messages.show(e.message);
    } finally {
      if (mounted) setState(() => _cancelling.remove(order.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = ordersProvider((
      portfolioId: widget.portfolioId,
      status: widget.status,
    ));
    final notifier = ref.watch(list.notifier);
    return PagedListView(
      value: ref.watch(list),
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          widget.header,
          _StatusFilter(
            selected: widget.status,
            onChanged: widget.onStatusChanged,
          ),
        ],
      ),
      itemBuilder: (context, order) => OrderRow(
        order: order,
        onCancel: _cancelling.contains(order.id)
            ? null
            : () => _cancel(order, notifier),
      ),
      onLoadMore: notifier.loadMore,
      onRefresh: notifier.reload,
      onRetry: () => ref.invalidate(list),
      refreshMessage: 'Emirler yenileniyor',
      staleMessage: 'Emirler güncellenemiyor',
      empty: widget.status == null
          ? EmptyState(
              title: 'Bu portföyde henüz emir yok',
              message:
                  "Piyasalar'dan bir varlık seçip emir "
                  'verebilirsin.',
            )
          : EmptyState(
              title: 'Bu durumda emir yok',
              actions: [
                OutlinedButton(
                  onPressed: () => widget.onStatusChanged(null),
                  child: const Text('Tüm emirleri göster'),
                ),
              ],
            ),
    );
  }
}

/// Durum süzgeci (M38). Sığmazsa yana kayar.
class _StatusFilter extends StatelessWidget {
  const _StatusFilter({required this.selected, required this.onChanged});

  static const _options = [
    (null, 'Tümü'),
    (OrderStatus.pending, 'Bekleyen'),
    (OrderStatus.filled, 'Gerçekleşen'),
    (OrderStatus.rejected, 'Reddedilen'),
    (OrderStatus.cancelled, 'İptal'),
  ];

  final OrderStatus? selected;
  final ValueChanged<OrderStatus?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
        child: Row(
          children: [
            for (final (status, label) in _options)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Semantics(
                  selected: status == selected,
                  child: OutlinedButton(
                    // Görünen yükseklik 40, dokunma alanı 48 dp'dir.
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      textStyle: theme.textTheme.labelMedium,
                      backgroundColor: status == selected
                          ? scheme.primary
                          : null,
                      foregroundColor: status == selected
                          ? scheme.onPrimary
                          : scheme.onSurface,
                      side: BorderSide(
                        color: status == selected
                            ? scheme.primary
                            : AppColors.of(context).choiceLine,
                        width: 1.5,
                      ),
                    ),
                    onPressed: () => onChanged(status),
                    child: Text(label),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
