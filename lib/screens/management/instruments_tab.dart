// P13 – Piyasa yönetimi: varlıklar
import 'dart:async';

import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/instrument_filter.dart';
import 'package:borsalig_mobile/models/instrument_request.dart';
import 'package:borsalig_mobile/models/priced_instrument.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/instrument_providers.dart';
import 'package:borsalig_mobile/providers/permission_providers.dart';
import 'package:borsalig_mobile/providers/settings_providers.dart';
import 'package:borsalig_mobile/screens/management/instrument_in_use_dialog.dart';
import 'package:borsalig_mobile/screens/markets/market_filter.dart';
import 'package:borsalig_mobile/widgets/action_bar.dart';
import 'package:borsalig_mobile/widgets/confirm_dialog.dart';
import 'package:borsalig_mobile/widgets/empty_state.dart';
import 'package:borsalig_mobile/widgets/instrument_row.dart';
import 'package:borsalig_mobile/widgets/paged_list_view.dart';
import 'package:borsalig_mobile/widgets/permission_gate.dart';
import 'package:borsalig_mobile/widgets/row_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Pasifler dahil varlıklar, fiyatları ve satır menüsü (FR-MKT-10…13).
class InstrumentsTab extends ConsumerStatefulWidget {
  const InstrumentsTab({super.key});

  @override
  ConsumerState<InstrumentsTab> createState() => _InstrumentsTabState();
}

class _InstrumentsTabState extends ConsumerState<InstrumentsTab> {
  static const _all = InstrumentFilter(includeInactive: true);

  final _scroll = ScrollController();
  InstrumentFilter _filter = _all;

  /// Silme veya pasifleştirme cevabı beklenen varlıklar.
  final _busy = <int>{};

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _apply(InstrumentFilter filter) {
    if (filter == _filter) return;
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() => _filter = filter);
  }

  Future<void> _delete(PricedInstrument item) async {
    final instrument = item.instrument;
    // Beklerken ekran kapanabilir, mesaj yine de gösterilir.
    final messages = ref.read(messageProvider.notifier);
    final actions = ref.read(instrumentActionsProvider);
    final confirmed = await showConfirmDialog(
      context,
      title: '${instrument.symbol} silinsin mi?',
      message: 'Varlık silinir. Bu işlem geri alınamaz.',
      confirmLabel: 'Varlığı sil',
      danger: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy.add(instrument.id));
    try {
      await actions.delete(instrument.id);
      messages.show('Varlık silindi');
      _removeRow(item);
    } on ApiException catch (e) {
      if (e.status == 404) _removeRow(item);
      if (e.status == 422 && mounted) {
        await _offerDeactivation(item, e.message);
      } else if (!e.handledBySession) {
        messages.show(e.writeMessage);
      }
    } finally {
      if (mounted) setState(() => _busy.remove(instrument.id));
    }
  }

  /// Kullanılan varlık silinemez. Diyalogdaki seçim onaydır, yeniden
  /// sorulmaz.
  Future<void> _offerDeactivation(PricedInstrument item, String reason) async {
    final instrument = item.instrument;
    final messages = ref.read(messageProvider.notifier);
    final actions = ref.read(instrumentActionsProvider);
    final deactivate = await showInstrumentInUseDialog(
      context,
      message: reason,
      canDeactivate:
          instrument.active &&
          ref.read(permissionsProvider).contains(Permissions.instrumentUpdate),
    );
    if (!deactivate) return;
    try {
      await actions.update(
        instrument.id,
        InstrumentUpdateRequest(
          name: instrument.name,
          sectorId: instrument.sectorId,
          active: false,
        ),
      );
      messages.show('Varlık pasifleştirildi');
      _reread();
    } on ApiException catch (e) {
      if (!e.handledBySession) messages.show(e.writeMessage);
      if (e.status == 404) _removeRow(item);
      // Cevabı gelmeyen istek yapılmış olabilir.
      if (e.isNetwork) _reread();
    }
  }

  /// Silinen satır ekrandaki listeden hemen kalkar. Sekme kapandıysa liste
  /// sonraki açılışta zaten yeniden okunur.
  void _removeRow(PricedInstrument item) {
    if (!mounted) return;
    final notifier = ref.read(instrumentsProvider(_filter).notifier);
    unawaited(notifier.removeItem(item));
  }

  void _reread() {
    if (!mounted) return;
    final notifier = ref.read(instrumentsProvider(_filter).notifier);
    unawaited(notifier.refreshAfterChange());
  }

  @override
  Widget build(BuildContext context) {
    final list = instrumentsProvider(_filter);
    final notifier = ref.watch(list.notifier);
    final isPinned = ActionBar.isPinned(context);
    final newInstrument = SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: () => context.push(Routes.newInstrument),
        child: const Text('Varlık ekle'),
      ),
    );
    return SafeArea(
      top: false,
      child: Column(
        children: [
          Expanded(
            child: PagedListView(
              value: ref.watch(list),
              controller: _scroll,
              header: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MarketFilter(filter: _filter, onChanged: _apply),
                  if (!isPinned)
                    PermissionGate(
                      permission: Permissions.instrumentCreate,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                        child: newInstrument,
                      ),
                    ),
                ],
              ),
              itemBuilder: (context, item) => InstrumentRow(
                key: ValueKey(item.instrument.id),
                symbol: item.instrument.symbol,
                name: item.instrument.name,
                price: item.instrument.currentPrice,
                note: item.instrument.marketCode,
                isPassive: !item.instrument.active,
                direction: item.direction,
                trailing: _menu(item),
              ),
              onLoadMore: notifier.loadMore,
              onRefresh: notifier.reload,
              onRetry: () {
                ref.invalidate(list);
                MarketFilter.retryFailed(ref);
              },
              empty: EmptyState(
                title: 'Bu süzgece uyan varlık yok',
                actions: [
                  OutlinedButton(
                    onPressed: () => _apply(_all),
                    child: const Text('Filtreleri temizle'),
                  ),
                ],
              ),
            ),
          ),
          if (isPinned)
            PermissionGate(
              permission: Permissions.instrumentCreate,
              child: ActionBar(child: newInstrument),
            ),
        ],
      ),
    );
  }

  /// Kodu olan seçenekler. Hiçbiri yoksa simge de çizilmez.
  Widget? _menu(PricedInstrument item) {
    final instrument = item.instrument;
    final owned = ref.watch(permissionsProvider);
    final developerMode = ref.watch(developerModeProvider);
    final options = [
      for (final (code, label, action) in [
        (
          Permissions.instrumentUpdate,
          'Düzenle',
          () =>
              unawaited(context.push(Routes.editInstrument, extra: instrument)),
        ),
        (Permissions.instrumentDelete, 'Sil', () => unawaited(_delete(item))),
      ])
        if (owned.contains(code))
          (label, action)
        else if (developerMode)
          ('$label (geliştirici)', action),
    ];
    if (options.isEmpty) return null;
    return RowMenu(
      tooltip: '${instrument.symbol} seçenekleri',
      enabled: !_busy.contains(instrument.id),
      options: options,
    );
  }
}
