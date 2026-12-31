// P09 – Bildirimler ekranı
import 'dart:async';

import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/models/app_notification.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/notification_providers.dart';
import 'package:borsalig_mobile/providers/permission_providers.dart';
import 'package:borsalig_mobile/screens/notifications/notification_row.dart';
import 'package:borsalig_mobile/screens/notifications/notification_target.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/empty_state.dart';
import 'package:borsalig_mobile/widgets/paged_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Kendi gününün ilki olan bildirimlerin id'leri. Gün, gelen zamandan okunur;
/// dönüştürülmez ve cihaz saatiyle karşılaştırılmaz (M27).
Set<int> firstOfDayIds(List<AppNotification> items) {
  final ids = <int>{};
  DateTime? previous;
  for (final item in items) {
    final time = item.createdAt;
    final day = DateTime(time.year, time.month, time.day);
    if (day != previous) ids.add(item.id);
    previous = day;
  }
  return ids;
}

/// Kullanıcının bildirimleri, yeniden eskiye (FR-NTF-01…03).
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _isMarkingAll = false;

  /// Açılan sayfa kapanana kadar ikinci dokunuş yeni sayfa açmaz.
  bool _isOpening = false;

  Future<void> _markAllRead() async {
    // Beklerken ekran kapanabilir, mesaj yine de gösterilir.
    final messages = ref.read(messageProvider.notifier);
    setState(() => _isMarkingAll = true);
    try {
      await ref.read(notificationActionsProvider).markAllRead();
    } on ApiException catch (e) {
      if (!e.handledBySession) messages.show(e.writeMessage);
    } finally {
      if (mounted) setState(() => _isMarkingAll = false);
    }
  }

  Future<void> _open(AppNotification notification) async {
    if (_isOpening) return;
    // Sayfa cevabı beklemeden açılır.
    unawaited(ref.read(notificationActionsProvider).markRead(notification));
    final target = NotificationTarget.of(notification.type);
    // Rolü değişen kullanıcının eski bildirimi: yetkisi olmayan sayfaya
    // gidilmez, "erişim yetkin yok" mesajı da çıkmaz.
    if (target == null ||
        !Permissions.matches({
          target.permission,
        }, ref.read(permissionsProvider))) {
      return;
    }
    // Aynı ekran altta açık olabilir, eski verisiyle görünmesin.
    target.providers.forEach(ref.invalidate);
    if (target.isTab) {
      context.go(target.path);
      return;
    }
    _isOpening = true;
    await context.push(target.path);
    _isOpening = false;
  }

  @override
  Widget build(BuildContext context) {
    final notifications = ref.watch(notificationsProvider);
    final notifier = ref.watch(notificationsProvider.notifier);
    final unread = ref.watch(unreadCountProvider).value ?? 0;
    final firstOfDay = firstOfDayIds(notifications.value?.items ?? const []);
    return Scaffold(
      appBar: const AppTopBar(
        title: 'Bildirimler',
        showBack: true,
        showBell: false,
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: PagedListView(
          value: notifications,
          header: unread == 0
              ? null
              : _UnreadBar(
                  count: unread,
                  onMarkAllRead: _isMarkingAll ? null : _markAllRead,
                ),
          itemBuilder: (context, item) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (firstOfDay.contains(item.id)) _DayHeader(item.createdAt),
              NotificationRow(
                key: ValueKey(item.id),
                notification: item,
                onTap: () => _open(item),
              ),
            ],
          ),
          onLoadMore: notifier.loadMore,
          onRefresh: () => Future.wait([
            notifier.reload(),
            ref.read(unreadCountProvider.notifier).refresh(),
          ]),
          onRetry: () => ref.invalidate(notificationsProvider),
          refreshMessage: 'Bildirimler yenileniyor',
          staleMessage: 'Bildirimler güncellenemiyor',
          empty: EmptyState(title: 'Bildirimin yok'),
        ),
      ),
    );
  }
}

/// "3 okunmamış" ve "Tümünü okundu yap".
class _UnreadBar extends StatelessWidget {
  const _UnreadBar({required this.count, required this.onMarkAllRead});

  final int count;

  /// İstek sürerken null, buton kilitlenir.
  final VoidCallback? onMarkAllRead;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$count okunmamış',
              style: theme.textTheme.bodyMedium!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          TextButton(
            onPressed: onMarkAllRead,
            child: const Text('Tümünü okundu yap'),
          ),
        ],
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader(this.day);

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Semantics(
        header: true,
        child: Text(
          Formatters.date(day),
          style: theme.textTheme.labelMedium!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
