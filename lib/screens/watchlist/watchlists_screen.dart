// P08 – Takip ettiklerim ekranı
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/models/watchlist.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/watchlist_providers.dart';
import 'package:borsalig_mobile/screens/watchlist/watchlist_name_dialog.dart';
import 'package:borsalig_mobile/widgets/action_bar.dart';
import 'package:borsalig_mobile/widgets/app_tabs.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/confirm_dialog.dart';
import 'package:borsalig_mobile/widgets/empty_state.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/instrument_row.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/refresh_bar.dart';
import 'package:borsalig_mobile/widgets/row_menu.dart';
import 'package:borsalig_mobile/widgets/top_bar_shortcuts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Kullanıcının listeleri ve içlerindeki varlıklar (FR-WCH-01…04, 06).
class WatchlistsScreen extends ConsumerStatefulWidget {
  const WatchlistsScreen({super.key});

  @override
  ConsumerState<WatchlistsScreen> createState() => _WatchlistsScreenState();
}

class _WatchlistsScreenState extends ConsumerState<WatchlistsScreen> {
  /// Listede yoksa (silindiyse) ilk liste gösterilir. Cihaza yazılmaz.
  int? _selectedId;
  bool _refreshing = false;
  bool _deleting = false;

  /// Çıkarma cevabı beklenen satırlar: liste ve varlık id'si.
  final _removing = <(int, int)>{};

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    ref.invalidate(watchlistsProvider);
    await _reloaded();
    if (mounted) setState(() => _refreshing = false);
  }

  /// Yeniden okunan listeler gelene kadar bekler. Okuma hata alırsa ekran
  /// bunu üstteki şeritle gösterir.
  Future<void> _reloaded() async {
    if (!mounted) return;
    try {
      await ref.read(watchlistsProvider.future);
    } on ApiException {
      return;
    }
  }

  Future<void> _create() async {
    final created = await showWatchlistNameDialog(context);
    if (created == null || !mounted) return;
    ref.read(messageProvider.notifier).show('Liste oluşturuldu');
    // Yeni liste gelene kadar açık olan liste görünür kalır.
    await _reloaded();
    if (mounted) setState(() => _selectedId = created.id);
  }

  Future<void> _rename(Watchlist list) async {
    final renamed = await showWatchlistNameDialog(context, renamed: list);
    if (renamed == null || !mounted) return;
    ref.read(messageProvider.notifier).show('Listenin adı değişti');
  }

  Future<void> _delete(Watchlist list) async {
    // Beklerken ekran kapanabilir, mesaj yine de gösterilir.
    final messages = ref.read(messageProvider.notifier);
    final actions = ref.read(watchlistActionsProvider);
    final confirmed = await showConfirmDialog(
      context,
      title: 'Liste silinsin mi?',
      message:
          'Liste ve içindeki varlıklar listeden kalkar, varlıklar '
          'etkilenmez.',
      confirmLabel: 'Listeyi sil',
      danger: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _deleting = true);
    try {
      await actions.delete(list.id);
      messages.show('Liste silindi');
      // Silinen liste yeni cevapta yoktur, ilk liste kendiliğinden seçilir.
      await _reloaded();
    } on ApiException catch (e) {
      if (!e.handledBySession) messages.show(e.writeMessage);
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  Future<void> _remove(Watchlist list, WatchlistItem item) async {
    final key = (list.id, item.instrumentId);
    if (_removing.contains(key)) return;
    final messages = ref.read(messageProvider.notifier);
    final actions = ref.read(watchlistActionsProvider);
    setState(() => _removing.add(key));
    try {
      await actions.removeItem(list.id, item.instrumentId);
      messages.show(
        '${item.symbol}, ${list.name} listesinden çıkarıldı',
        action: MessageAction('Geri al', () => _undo(actions, messages, key)),
      );
      // Kaydırılan satır, liste gelene kadar çekili kalır. Yoksa bir an yerine
      // döner, sonra kaybolurdu.
      await _reloaded();
    } on ApiException catch (e) {
      if (!e.handledBySession) messages.show(e.writeMessage);
    } finally {
      if (mounted) setState(() => _removing.remove(key));
    }
  }

  /// Ekran kapandıktan sonra da çalışır, bu yüzden `static`: ekranın `ref`'ine
  /// ulaşamaz.
  static Future<void> _undo(
    WatchlistActions actions,
    MessageNotifier messages,
    (int, int) key,
  ) async {
    final (listId, instrumentId) = key;
    try {
      await actions.addItem(listId, instrumentId);
    } on ApiException catch (e) {
      if (!e.handledBySession) messages.show(e.writeMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(watchlistsProvider);
    final lists = value.value ?? const <Watchlist>[];
    final selected =
        lists.where((list) => list.id == _selectedId).firstOrNull ??
        lists.firstOrNull;
    return Scaffold(
      appBar: AppTopBar(
        title: 'Takip ettiklerim',
        showBack: true,
        actions: const [AlertsShortcut()],
        bottom: selected == null
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(52),
                child: AppTabs(
                  labels: [for (final list in lists) list.name],
                  selected: lists.indexOf(selected),
                  onBand: true,
                  equalWidth: false,
                  onChanged: (index) =>
                      setState(() => _selectedId = lists[index].id),
                ),
              ),
      ),
      body: SafeArea(
        top: false,
        child: value.when(
          skipLoadingOnReload: true,
          skipLoadingOnRefresh: value.hasValue,
          skipError: true,
          loading: () => const LoadingView(skeleton: 8),
          error: (error, _) => ErrorView(
            error: error,
            onRetry: () => ref.invalidate(watchlistsProvider),
          ),
          data: (_) => selected == null
              ? EmptyState(
                  title: 'Henüz listen yok',
                  actions: [
                    FilledButton(
                      onPressed: _create,
                      child: const Text('Liste oluştur'),
                    ),
                  ],
                )
              : _content(selected, isStale: value.hasError),
        ),
      ),
    );
  }

  Widget _content(Watchlist list, {required bool isStale}) {
    final isPinned = ActionBar.isPinned(context);
    final actions = ButtonPair(
      first: OutlinedButton(
        onPressed: _create,
        child: const Text('Yeni liste'),
      ),
      second: FilledButton(
        onPressed: () => context.go(Routes.markets),
        child: const Text('Varlık ekle'),
      ),
    );
    return Column(
      children: [
        if (_refreshing) const RefreshBar() else if (isStale) const StaleBar(),
        Expanded(
          child: _Items(
            // Sekme değişince liste baştan başlar.
            key: ValueKey(list.id),
            list: list,
            header: _ListHeader(
              count: list.items.length,
              isEnabled: !_deleting,
              onRename: () => _rename(list),
              onDelete: () => _delete(list),
            ),
            removing: {
              for (final (listId, instrumentId) in _removing)
                if (listId == list.id) instrumentId,
            },
            actions: isPinned
                ? null
                : Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: actions,
                  ),
            onRefresh: _refresh,
            onRemove: (item) => _remove(list, item),
          ),
        ),
        if (isPinned) ActionBar(child: actions),
      ],
    );
  }
}

/// Seçili listenin satırları.
class _Items extends StatelessWidget {
  const _Items({
    super.key,
    required this.list,
    required this.actions,
    required this.header,
    required this.removing,
    required this.onRefresh,
    required this.onRemove,
  });

  final Watchlist list;

  /// Alçak pencerede listenin üstündeki butonlar.
  final Widget? actions;
  final Widget header;

  /// Çıkarılmakta olan varlıkların id'leri.
  final Set<int> removing;
  final Future<void> Function() onRefresh;
  final Future<void> Function(WatchlistItem) onRemove;

  @override
  Widget build(BuildContext context) => RefreshIndicator.noSpinner(
    onRefresh: onRefresh,
    child: CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: actions),
        SliverToBoxAdapter(child: header),
        if (list.items.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              title: "Bu listede varlık yok, Piyasalar'dan ekleyebilirsin",
            ),
          )
        else
          SliverList.builder(
            itemCount: list.items.length,
            itemBuilder: (context, index) {
              final item = list.items[index];
              return _ItemRow(
                key: ValueKey(item.instrumentId),
                item: item,
                isRemoving: removing.contains(item.instrumentId),
                onRemove: () => onRemove(item),
              );
            },
          ),
      ],
    ),
  );
}

/// "4 varlık" ve "Listeyi düzenle" menüsü.
class _ListHeader extends StatelessWidget {
  const _ListHeader({
    required this.count,
    required this.isEnabled,
    required this.onRename,
    required this.onDelete,
  });

  final int count;

  /// Liste silinirken false.
  final bool isEnabled;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.only(left: 20, right: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${Formatters.quantity(count)} varlık',
              style: theme.textTheme.bodyMedium!.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          RowMenu(
            tooltip: 'Listeyi düzenle',
            enabled: isEnabled,
            options: [('Yeniden adlandır', onRename), ('Sil', onDelete)],
            child: Semantics(
              button: true,
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Listeyi düzenle',
                      style: theme.textTheme.labelLarge!.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                    Icon(Icons.arrow_drop_down, color: scheme.primary),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Varlık satırı. Sola kaydırınca veya menüsünden listeden çıkarılır.
class _ItemRow extends StatelessWidget {
  const _ItemRow({
    super.key,
    required this.item,
    required this.isRemoving,
    required this.onRemove,
  });

  final WatchlistItem item;
  final bool isRemoving;
  final Future<void> Function() onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // `Dismissible`: çocuğunu parmakla yana kaydırtır ve altındaki zemini
    // gösterir.
    return Dismissible(
      key: ValueKey(item.instrumentId),
      direction: DismissDirection.endToStart,
      // Satırı buradaki cevap değil, yeniden okunan liste kaldırır.
      confirmDismiss: (_) async {
        await onRemove();
        return false;
      },
      background: Container(
        color: scheme.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Text(
          isRemoving ? 'Çıkarılıyor' : 'Çıkar',
          style: theme.textTheme.titleSmall!.copyWith(color: scheme.onError),
        ),
      ),
      child: ColoredBox(
        color: scheme.surface,
        child: InstrumentRow(
          symbol: item.symbol,
          name: item.name,
          price: item.currentPrice,
          isPassive: !item.active,
          onTap: () => context.push(Routes.instrument(item.instrumentId)),
          trailing: RowMenu(
            tooltip: '${item.symbol} seçenekleri',
            enabled: !isRemoving,
            options: [('Listeden çıkar', onRemove)],
          ),
        ),
      ),
    );
  }
}
