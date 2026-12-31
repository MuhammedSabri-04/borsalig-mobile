// P05 – Piyasalar ekranı, P08 – takip ve alarm kısayolları
import 'dart:async';

import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/models/instrument_filter.dart';
import 'package:borsalig_mobile/providers/instrument_providers.dart';
import 'package:borsalig_mobile/screens/markets/market_filter.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/empty_state.dart';
import 'package:borsalig_mobile/widgets/instrument_row.dart';
import 'package:borsalig_mobile/widgets/paged_list_view.dart';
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
  static const _searchDelay = Duration(milliseconds: 400);

  final _search = TextEditingController();
  final _scroll = ScrollController();
  Timer? _searchTimer;
  InstrumentFilter _filter = const InstrumentFilter();

  @override
  void dispose() {
    _searchTimer?.cancel();
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onSearchChanged(String _) {
    _searchTimer?.cancel();
    _searchTimer = Timer(_searchDelay, () => _apply(_filter));
  }

  /// Yazılmış ama henüz istenmemiş arama metni her seçimde birlikte uygulanır.
  void _apply(InstrumentFilter filter) {
    _searchTimer?.cancel();
    final next = filter.withQuery(_search.text);
    if (next == _filter) return;
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() => _filter = next);
  }

  void _clearSearch() {
    _search.clear();
    _apply(_filter);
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
        bottom: _SearchBar(
          controller: _search,
          onChanged: _onSearchChanged,
          onSubmitted: () => _apply(_filter),
          onClear: _clearSearch,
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

/// Üst bandın içindeki arama kutusu.
class _SearchBar extends StatelessWidget implements PreferredSizeWidget {
  const _SearchBar({
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  static const _height = 48.0;
  static const _bottomPadding = 16.0;

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;
  final VoidCallback onClear;

  @override
  Size get preferredSize => const Size.fromHeight(_height + _bottomPadding);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, _bottomPadding),
      child: SizedBox(
        height: _height,
        // Metin değişince sadece bu parça yeniden çizilir.
        child: ValueListenableBuilder(
          valueListenable: controller,
          builder: (context, value, _) => TextField(
            controller: controller,
            onChanged: onChanged,
            onSubmitted: (_) => onSubmitted(),
            textInputAction: TextInputAction.search,
            autocorrect: false,
            style: theme.textTheme.bodyLarge!.copyWith(color: scheme.onSurface),
            decoration: InputDecoration(
              hintText: 'Sembol veya ad ara',
              filled: true,
              fillColor: scheme.surface,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14),
              // Temadaki odak rengi bandla aynıdır, burada görünmezdi.
              focusedBorder: OutlineInputBorder(
                borderRadius: const BorderRadius.all(Radius.circular(4)),
                borderSide: BorderSide(
                  color: AppColors.of(context).accent,
                  width: 2,
                ),
              ),
              prefixIcon: Icon(Icons.search, color: scheme.onSurfaceVariant),
              suffixIcon: value.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Aramayı temizle',
                      onPressed: onClear,
                      icon: Icon(Icons.close, color: scheme.onSurfaceVariant),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
