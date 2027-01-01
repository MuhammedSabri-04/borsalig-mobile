// P09 – Bildirim provider'ları, P09B – silme
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/app_notification.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/providers/paged_notifier.dart';
import 'package:borsalig_mobile/providers/periodic_refresh.dart';
import 'package:borsalig_mobile/repositories/impl/notification_repository_impl.dart';
import 'package:borsalig_mobile/repositories/notification_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationRepositoryProvider = Provider<INotificationRepository>(
  (ref) => NotificationRepositoryImpl(ref.watch(apiClientProvider)),
);

/// Zildeki okunmamış sayısı. Zil görünmüyorken istenmez (FR-MOB-11).
final unreadCountProvider =
    AsyncNotifierProvider.autoDispose<UnreadCountNotifier, int>(
      UnreadCountNotifier.new,
    );

class UnreadCountNotifier extends AsyncNotifier<int> with PeriodicRefresh<int> {
  static const _interval = Duration(seconds: 30);

  /// Başlamış okumaların sayısı.
  int _reads = 0;

  @override
  Future<int> build() async {
    refreshEvery(_interval);
    try {
      return await fetch();
    } on ApiException {
      // Zilde "Tekrar dene" yoktur ve yenileme, ilk değeri olmayan veriyi
      // okumaz. 0 dönmeseydi rozet hiç gelmezdi.
      return 0;
    }
  }

  @override
  Future<int> fetch() {
    _reads++;
    return ref.read(notificationRepositoryProvider).getUnreadCount();
  }

  /// Okundu ve silme işlemlerinden sonra okur. O sırada süren bir okuma eski sayıyı
  /// getirebilir: önce onun bitmesi beklenir, ardından yeniden okunur.
  Future<void> refreshAfterRead() async {
    final before = _reads;
    await refresh();
    if (ref.mounted && _reads == before) await refresh();
  }
}

/// Kullanıcının bildirimleri, yeniden eskiye. Periyodik yenilenmez.
final notificationsProvider =
    AsyncNotifierProvider.autoDispose<
      NotificationsNotifier,
      PagedState<AppNotification>
    >(NotificationsNotifier.new);

class NotificationsNotifier extends PagedNotifier<AppNotification> {
  @override
  Future<PageResult<AppNotification>> fetchPage(int page, int size) => ref
      .read(notificationRepositoryProvider)
      .getNotifications(page: page, size: size);

  @override
  Object idOf(AppNotification item) => item.id;

  /// Satır yerinde değişir, kaydırma yeri bozulmaz.
  void replace(AppNotification notification) {
    final now = state.value;
    if (now == null) return;
    state = AsyncData(
      PagedState(
        items: [
          for (final item in now.items)
            item.id == notification.id ? notification : item,
        ],
        pages: now.pages,
        hasMore: now.hasMore,
        isLoadingMore: now.isLoadingMore,
        moreError: now.moreError,
      ),
    );
  }
}

/// Okundu ve silme işlemleri. İstek sürerken sayfa değişebilir; istek ve
/// sonrasındaki yenileme yine tamamlansın diye uygulamanın ömründedir.
final notificationActionsProvider = Provider<NotificationActions>(
  NotificationActions.new,
);

class NotificationActions {
  NotificationActions(this._ref);

  final Ref _ref;

  /// Cevabı beklenen bildirimler.
  final _reading = <int>{};

  INotificationRepository get _repository =>
      _ref.read(notificationRepositoryProvider);

  /// Hata fırlatmaz: kullanıcı başka sayfaya geçmiştir, bildirim okunmamış
  /// kalır.
  Future<void> markRead(AppNotification notification) async {
    if (notification.isRead || !_reading.add(notification.id)) return;
    try {
      final updated = await _repository.markRead(notification.id);
      if (_ref.read(notificationsProvider.exists)) {
        _ref.read(notificationsProvider.notifier).replace(updated);
      }
    } on ApiException {
      // Mesaj gösterilmez, 401 ve 403'ü oturum katmanı gösterir.
    } finally {
      _reading.remove(notification.id);
    }
    await _refreshCount();
  }

  Future<void> markAllRead() => _sendForAll(_repository.markAllRead);

  Future<void> deleteRead() => _sendForAll(_repository.deleteRead);

  /// Satırı backend'in cevabı kaldırır: silindiyse veya başka cihazda zaten
  /// silinmişse (404). Hata ekrana fırlatılır.
  Future<void> delete(AppNotification notification) async {
    try {
      await _repository.delete(notification.id);
      await _removeRow(notification);
    } on ApiException catch (e) {
      if (e.status == 404) await _removeRow(notification);
      rethrow;
    } finally {
      // Cevabı gelmeyen istek de yapılmış olabilir. Mesaj bunu beklemez.
      unawaited(_refreshCount());
    }
  }

  Future<void> _removeRow(AppNotification notification) async {
    if (_ref.read(notificationsProvider.exists)) {
      await _ref.read(notificationsProvider.notifier).removeItem(notification);
    }
  }

  /// Bütün bildirimleri ilgilendiren istek. Hata ekrana fırlatılır, liste o
  /// zaman değişmez.
  Future<void> _sendForAll(Future<void> Function() send) async {
    try {
      await send();
    } on ApiException {
      // Cevabı gelmeyen istek de yapılmış olabilir. Mesaj bunu beklemez.
      unawaited(_refreshCount());
      rethrow;
    }
    await Future.wait([
      if (_ref.read(notificationsProvider.exists))
        _ref.read(notificationsProvider.notifier).reload(),
      _refreshCount(),
    ]);
  }

  /// Sayı elle azaltılmaz, backend'den okunur. Onu izleyen ekran yoksa istek
  /// atılmaz.
  Future<void> _refreshCount() async {
    if (_ref.read(unreadCountProvider.exists)) {
      await _ref.read(unreadCountProvider.notifier).refreshAfterRead();
    }
  }
}
