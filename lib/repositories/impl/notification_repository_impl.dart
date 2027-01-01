// P09 – Bildirim repository implementasyonu, P09B – silme
import 'package:borsalig_mobile/models/app_notification.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/repositories/notification_repository.dart';
import 'package:borsalig_mobile/services/api_client.dart';

class NotificationRepositoryImpl implements INotificationRepository {
  NotificationRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<PageResult<AppNotification>> getNotifications({
    required int page,
    required int size,
  }) async {
    final data = await _api.get(
      '/notifications',
      query: {'page': page, 'size': size},
    );
    return PageResult.fromJson(
      data as Map<String, dynamic>,
      AppNotification.fromJson,
    );
  }

  @override
  Future<int> getUnreadCount() async {
    final data = await _api.get('/notifications/unread-count');
    return (data as Map<String, dynamic>)['count'] as int;
  }

  @override
  Future<AppNotification> markRead(int id) async {
    final data = await _api.put('/notifications/$id/read');
    return AppNotification.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<void> markAllRead() => _api.put('/notifications/read-all');

  @override
  Future<void> delete(int id) => _api.delete('/notifications/$id');

  @override
  Future<void> deleteRead() => _api.delete('/notifications/read');
}
