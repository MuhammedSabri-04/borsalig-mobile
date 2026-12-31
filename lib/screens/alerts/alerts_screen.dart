// P08 – Fiyat alarmları ekranı
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/price_alert.dart';
import 'package:borsalig_mobile/providers/alert_providers.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/screens/alerts/alert_row.dart';
import 'package:borsalig_mobile/widgets/action_bar.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/confirm_dialog.dart';
import 'package:borsalig_mobile/widgets/empty_state.dart';
import 'package:borsalig_mobile/widgets/paged_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Kullanıcının alarmları, yeniden eskiye (FR-ALR-04, 06, 07).
class AlertsScreen extends ConsumerStatefulWidget {
  const AlertsScreen({super.key});

  @override
  ConsumerState<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends ConsumerState<AlertsScreen> {
  /// Silme cevabı beklenen alarmlar.
  final _deleting = <int>{};

  Future<void> _delete(PriceAlert alert) async {
    // Beklerken ekran kapanabilir, mesaj yine de gösterilir.
    final messages = ref.read(messageProvider.notifier);
    final actions = ref.read(alertActionsProvider);
    final confirmed = await showConfirmDialog(
      context,
      title: 'Alarm silinsin mi?',
      message: '${alert.symbol} alarmı silinir.',
      confirmLabel: 'Alarmı sil',
      danger: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _deleting.add(alert.id));
    try {
      await actions.delete(alert.id);
      messages.show('Alarm silindi');
    } on ApiException catch (e) {
      if (!e.handledBySession) messages.show(e.writeMessage);
    } finally {
      if (mounted) setState(() => _deleting.remove(alert.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.watch(alertsProvider.notifier);
    final isPinned = ActionBar.isPinned(context);
    final newAlert = SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: () => context.go(Routes.markets),
        child: const Text('Yeni alarm'),
      ),
    );
    return Scaffold(
      appBar: const AppTopBar(title: 'Fiyat alarmları', showBack: true),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: PagedListView(
                value: ref.watch(alertsProvider),
                header: isPinned
                    ? null
                    : Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                        child: newAlert,
                      ),
                itemBuilder: (context, alert) => AlertRow(
                  key: ValueKey(alert.id),
                  alert: alert,
                  onTap: () =>
                      context.push(Routes.instrument(alert.instrumentId)),
                  onDelete: _deleting.contains(alert.id)
                      ? null
                      : () => _delete(alert),
                ),
                onLoadMore: notifier.loadMore,
                onRefresh: notifier.reload,
                onRetry: () => ref.invalidate(alertsProvider),
                refreshMessage: 'Alarmlar yenileniyor',
                staleMessage: 'Alarmlar güncellenemiyor',
                empty: EmptyState(
                  title: 'Henüz alarmın yok',
                  message: 'Varlık detayından alarm kurabilirsin',
                ),
              ),
            ),
            if (isPinned) ActionBar(child: newAlert),
          ],
        ),
      ),
    );
  }
}
