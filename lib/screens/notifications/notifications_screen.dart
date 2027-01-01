// P09 – Bildirimler ekranı, P09B – silme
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
import 'package:borsalig_mobile/widgets/confirm_dialog.dart';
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

/// Kullanıcının bildirimleri, yeniden eskiye (FR-NTF-01…03, 07, 08).
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  /// "Tümünü okundu yap" veya "Okunmuşları sil" sürüyor. Biri bitmeden öbürü
  /// başlarsa yeni okunanlar da silinirdi.
  bool _isBusy = false;

  /// Silme cevabı beklenen bildirimler.
  final _deleting = <int>{};

  /// Açılan sayfa kapanana kadar ikinci dokunuş yeni sayfa açmaz.
  bool _isOpening = false;

  Future<void> _markAllRead() =>
      _sendForAll(ref.read(notificationActionsProvider).markAllRead);

  Future<void> _deleteRead() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Okunmuş bildirimler silinsin mi?',
      message:
          'Okunmuş bildirimlerinin hepsi silinir, geri getirilemez. '
          'Okunmamış olanlar kalır.',
      confirmLabel: 'Okunmuşları sil',
      danger: true,
    );
    if (!confirmed || !mounted) return;
    await _sendForAll(
      ref.read(notificationActionsProvider).deleteRead,
      success: 'Okunmuş bildirimler silindi',
    );
  }

  Future<void> _sendForAll(
    Future<void> Function() request, {
    String? success,
  }) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    await _send(request, success: success);
    if (mounted) setState(() => _isBusy = false);
  }

  Future<void> _delete(AppNotification notification) async {
    if (_deleting.contains(notification.id)) return;
    setState(() => _deleting.add(notification.id));
    await _send(
      () => ref.read(notificationActionsProvider).delete(notification),
      success: 'Bildirim silindi',
    );
    if (mounted) setState(() => _deleting.remove(notification.id));
  }

  /// Sonucu mesajla gösterir. Beklerken ekran kapansa da mesaj çıkar.
  Future<void> _send(Future<void> Function() request, {String? success}) async {
    final messages = ref.read(messageProvider.notifier);
    try {
      await request();
      if (success != null) messages.show(success);
    } on ApiException catch (e) {
      if (!e.handledBySession) messages.show(e.writeMessage);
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
    final items = notifications.value?.items ?? const <AppNotification>[];
    final firstOfDay = firstOfDayIds(items);
    final hasRead = items.any((item) => item.isRead);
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
          header: unread == 0 && !hasRead
              ? null
              : _ActionBar(
                  unread: unread,
                  // Sayı okunamadıysa 0'dır, listede okunmamış olabilir.
                  isAllRead: unread == 0 && items.every((item) => item.isRead),
                  hasRead: hasRead,
                  onMarkAllRead: _isBusy ? null : _markAllRead,
                  onDeleteRead: _isBusy ? null : _deleteRead,
                ),
          itemBuilder: (context, item) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (firstOfDay.contains(item.id)) _DayHeader(item.createdAt),
              NotificationRow(
                key: ValueKey(item.id),
                notification: item,
                isDeleting: _deleting.contains(item.id),
                onTap: () => _open(item),
                onDelete: () => _delete(item),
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

/// "3 okunmamış", "Tümünü okundu yap" ve "Okunmuşları sil".
class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.unread,
    required this.isAllRead,
    required this.hasRead,
    required this.onMarkAllRead,
    required this.onDeleteRead,
  });

  final int unread;
  final bool isAllRead;
  final bool hasRead;

  /// İstek sürerken ikisi de null, butonlar kilitlenir.
  final VoidCallback? onMarkAllRead;
  final VoidCallback? onDeleteRead;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
      // `Wrap`: yan yana sığmayan öğeyi alt satıra indirir.
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (unread > 0 || isAllRead)
            Padding(
              // Butonların iç boşluğu kadar: alt alta gelince hizalı durur.
              padding: const EdgeInsets.fromLTRB(12, 6, 0, 6),
              child: Text(
                isAllRead ? 'Hepsini okudun' : '$unread okunmamış',
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          Wrap(
            alignment: WrapAlignment.end,
            children: [
              if (unread > 0)
                TextButton(
                  onPressed: onMarkAllRead,
                  child: const Text('Tümünü okundu yap'),
                ),
              if (hasRead)
                TextButton(
                  onPressed: onDeleteRead,
                  child: const Text('Okunmuşları sil'),
                ),
            ],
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
