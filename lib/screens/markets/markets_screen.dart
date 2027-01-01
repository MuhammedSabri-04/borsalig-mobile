// P05 – Piyasalar ekranı, P08 – takip ve alarm kısayolları,
// P11 – arama kutusu ortak widget oldu
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/instrument_filter.dart';
import 'package:borsalig_mobile/providers/instrument_providers.dart';
import 'package:borsalig_mobile/screens/markets/market_filter.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/empty_state.dart';
import 'package:borsalig_mobile/widgets/instrument_row.dart';
import 'package:borsalig_mobile/widgets/paged_list_view.dart';
import 'package:borsalig_mobile/widgets/search_field.dart';
import 'package:borsalig_mobile/widgets/top_bar_shortcuts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Varlıklar, son fiyatları, arama ve süzgeçler (FR-MKT-01…03).
class MarketsScreen extends ConsumerStatefulWidget {
  const MarketsScreen({super.key});

  @override
  ConsumerState<MarketsScreen> createState() => _MarketsScreenState();
}

class _MarketsScreenState extends ConsumerState<MarketsScreen> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  InstrumentFilter _filter = const InstrumentFilter();

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Yazılmış ama henüz istenmemiş arama metni her seçimde birlikte uygulanır.
  void _apply(InstrumentFilter filter) {
    final next = filter.withQuery(_search.text);
    if (next == _filter) return;
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() => _filter = next);
  }

  void _clearAll() {
    _search.clear();
    _apply(const InstrumentFilter());
  }

  void _open(int instrumentId) {
    // Klavye kapanır, yoksa detaydan dönünce kendiliğinden yeniden açılırdı.
    FocusScope.of(context).unfocus();
    context.push(Routes.instrument(instrumentId));
  }

  @override
  Widget build(BuildContext context) {
    final list = instrumentsProvider(_filter);
    final notifier = ref.watch(list.notifier);
    return Scaffold(
      appBar: AppTopBar(
        title: 'Piyasalar',
        actions: const [WatchlistShortcut(), AlertsShortcut()],
        bottom: SearchField(
          controller: _search,
          hint: 'Sembol veya ad ara',
          onSearch: () => _apply(_filter),
        ),
      ),
      body: PagedListView(
        value: ref.watch(list),
        controller: _scroll,
        header: MarketFilter(filter: _filter, onChanged: _apply),
        itemBuilder: (context, item) => InstrumentRow(
          symbol: item.instrument.symbol,
          name: item.instrument.name,
          price: item.instrument.currentPrice,
          note: item.instrument.marketCode,
          direction: item.direction,
          onTap: () => _open(item.instrument.id),
        ),
        onLoadMore: notifier.loadMore,
        onRefresh: notifier.reload,
        onRetry: () {
          ref.invalidate(list);
          MarketFilter.retryFailed(ref);
        },
        empty: EmptyState(
          title: 'Aramana uyan varlık yok',
          message: 'Başka bir ad veya sembol dene ya da filtreleri temizle.',
          actions: [
            OutlinedButton(
              onPressed: _clearAll,
              child: const Text('Filtreleri temizle'),
            ),
          ],
        ),
      ),
    );
  }
}
