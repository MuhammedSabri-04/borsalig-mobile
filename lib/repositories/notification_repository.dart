// P09 – Bildirim repository arayüzü, P09B – silme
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

  /// Okunmamış bildirimi de siler. Geri alınamaz.
  Future<void> delete(int id);

  /// Bütün sayfalardaki okunmuş bildirimleri siler, okunmamışlar kalır.
  Future<void> deleteRead();
}
