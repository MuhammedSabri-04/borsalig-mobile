// P05 – Sayfalı liste görünümü
import 'package:borsalig_mobile/providers/paged_notifier.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/rank_bars_indicator.dart';
import 'package:borsalig_mobile/widgets/refresh_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Sayfalı listenin bütün durumları: yükleme, hata, boş, satırlar, sonraki
/// sayfa ve aşağı çekince yenileme (NFR-MOB-02, FR-MOB-14).
///
/// Sliver, kaydırma alanının bir parçasıdır. Süzgeç, şerit ve satırlar tek
/// `CustomScrollView` içinde ayrı sliver'lardır, bu yüzden birlikte kayarlar.
class PagedListView<T> extends StatefulWidget {
  const PagedListView({
    super.key,
    required this.value,
    required this.itemBuilder,
    required this.onLoadMore,
    required this.onRefresh,
    required this.onRetry,
    required this.empty,
    this.header,
    this.controller,
    this.refreshMessage = 'Fiyatlar yenileniyor',
    this.staleMessage = 'Fiyatlar güncellenemiyor',
  });

  /// Bundan alçak pencerede (yatay telefon) [header] listeyle birlikte kayar,
  /// yoksa satırlara yer kalmazdı.
  static const _pinnedHeaderMinHeight = 480.0;

  final AsyncValue<PagedState<T>> value;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final VoidCallback onLoadMore;
  final Future<void> Function() onRefresh;

  /// İlk yükleme hata aldığında "Tekrar dene".
  final VoidCallback onRetry;
  final Widget empty;

  /// Listenin üstündeki süzgeçler. Hata ve boş durumda da görünür.
  final Widget? header;
  final ScrollController? controller;
  final String refreshMessage;
  final String staleMessage;

  @override
  State<PagedListView<T>> createState() => _PagedListViewState<T>();
}

class _PagedListViewState<T> extends State<PagedListView<T>> {
  bool _refreshing = false;

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    try {
      await widget.onRefresh();
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    final header = widget.header;
    final isTall =
        MediaQuery.sizeOf(context).height >=
        PagedListView._pinnedHeaderMinHeight;
    final surface = Theme.of(context).colorScheme.surface;

    // Flutter'ın yuvarlak göstergesi yerine kendi şeridimiz çizilir (M33).
    return RefreshIndicator.noSpinner(
      onRefresh: _refresh,
      // İlk yükleme bitmeden veya hata ekranındayken çekilecek veri yoktur.
      notificationPredicate: (notification) =>
          value.hasValue && defaultScrollNotificationPredicate(notification),
      child: CustomScrollView(
        controller: widget.controller,
        // Az satırlı liste de aşağı çekilebilsin.
        physics: const AlwaysScrollableScrollPhysics(),
        // Aramadan sonra liste kaydırılınca klavye kapanır.
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          if (header != null)
            if (isTall)
              PinnedHeaderSliver(
                child: Material(color: surface, child: header),
              )
            else
              SliverToBoxAdapter(child: header),
          if (_refreshing)
            PinnedHeaderSliver(
              child: RefreshBar(message: widget.refreshMessage),
            )
          else if (value.hasValue && value.hasError)
            PinnedHeaderSliver(child: StaleBar(message: widget.staleMessage)),
          value.when(
            // Eldeki veri, arkada yenilenirken veya yenileme hata alınca kalır.
            // Veri yoksa "Tekrar dene" yükleme görünümüne döner.
            skipLoadingOnReload: true,
            skipLoadingOnRefresh: value.hasValue,
            skipError: true,
            loading: () =>
                const SliverToBoxAdapter(child: LoadingView(skeleton: 8)),
            error: (error, _) => SliverFillRemaining(
              hasScrollBody: false,
              child: ErrorView(error: error, onRetry: widget.onRetry),
            ),
            data: (state) => state.items.isEmpty
                ? SliverFillRemaining(hasScrollBody: false, child: widget.empty)
                // Alttaki öğe listenin son satırıdır: ayrı bir sliver olsaydı
                // ekrana gelmeden kurulur, sayfa erken istenirdi.
                : SliverList.builder(
                    itemCount: state.items.length + (state.hasMore ? 1 : 0),
                    itemBuilder: (context, index) => index < state.items.length
                        ? widget.itemBuilder(context, state.items[index])
                        : _NextPage(
                            // Yeni sayfa eklenince baştan kurulur ve
                            // sıradakini ister.
                            key: ValueKey(state.pages),
                            error: state.moreError?.message,
                            onLoadMore: widget.onLoadMore,
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Listenin sonu: çizildiği an sıradaki sayfayı ister. Sayfa hata aldıysa
/// kendiliğinden denemez, düğmeyi bekler.
class _NextPage extends StatefulWidget {
  const _NextPage({super.key, required this.error, required this.onLoadMore});

  final String? error;
  final VoidCallback onLoadMore;

  @override
  State<_NextPage> createState() => _NextPageState();
}

class _NextPageState extends State<_NextPage> {
  @override
  void initState() {
    super.initState();
    if (widget.error != null) return;
    // Çizim sürerken provider değiştirilemez, istek hemen sonraya bırakılır.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onLoadMore();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = widget.error;
    return Container(
      constraints: const BoxConstraints(minHeight: 72),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: error == null
          ? Center(
              child: Semantics(
                label: 'Yükleniyor',
                child: const RankBarsIndicator(),
              ),
            )
          : Row(
              children: [
                Expanded(
                  child: Text(
                    error,
                    style: theme.textTheme.bodyMedium!.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                TextButton(
                  onPressed: widget.onLoadMore,
                  child: const Text('Tekrar dene'),
                ),
              ],
            ),
    );
  }
}
