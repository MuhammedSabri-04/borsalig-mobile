// P09 – Bildirim repository arayüzü
import 'package:borsalig_mobile/models/app_notification.dart';
import 'package:borsalig_mobile/models/page_result.dart';

abstract interface class INotificationRepository {
  /// Yeniden eskiye.
  Future<PageResult<AppNotification>> getNotifications({
    required int page,
    required int size,
  });

  Future<int> getUnreadCount();

  /// Bildirimin son hâlini döner. Okunmuş bildirimde de hata vermez.
  Future<AppNotification> markRead(int id);

  Future<void> markAllRead();
}
