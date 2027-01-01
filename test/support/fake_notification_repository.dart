// P09 – Testler için sahte bildirim repository'si, P09B – silme
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/app_notification.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/repositories/notification_repository.dart';

AppNotification notification(
  int id, {
  String type = 'PRICE_ALERT',
  String title = 'Fiyat alarmı: BTC',
  String body =
      'BTC 96.000,00 TL hedefinize ulaştı. Şu anki fiyat: 96.420,00 TL',
  bool isRead = false,
  DateTime? createdAt,
}) => AppNotification(
  id: id,
  typeCode: type,
  title: title,
  body: body,
  isRead: isRead,
  createdAt: createdAt ?? DateTime(2026, 12, 24, 14, 12),
);

/// Gelen istekleri kaydeder, okundu ve silme işlemlerini sahte bildirimlere
/// uygular.
/// [error] doluysa hata verir, [gate] doluysa test onu tamamlayana kadar
/// cevap vermez.
class FakeNotificationRepository implements INotificationRepository {
  FakeNotificationRepository({List<AppNotification>? notifications})
    : notifications = notifications ?? [];

  /// Yeniden eskiye.
  List<AppNotification> notifications;

  /// Verilmezse listedeki okunmamışlar sayılır.
  int? unreadCount;
  ApiException? error;

  /// Sadece sayının ve sadece yazma işlemlerinin hatası.
  ApiException? countError;
  ApiException? writeError;
  Completer<void>? gate;

  int countRequests = 0;
  final listRequests = <({int page, int size})>[];
  final readIds = <int>[];
  int readAllCount = 0;
  final deletedIds = <int>[];
  int deleteReadCount = 0;

  Future<T> _answer<T>(T Function() value, [ApiException? ownError]) async {
    // Cevap istek anında belirlenir: test sonradan değiştirirse eski cevap gelir.
    final failure = ownError ?? error;
    final answer = failure == null ? value() : null;
    await gate?.future;
    if (failure != null) throw failure;
    return answer as T;
  }

  AppNotification _read(AppNotification item) => notification(
    item.id,
    type: item.typeCode,
    title: item.title,
    body: item.body,
    isRead: true,
    createdAt: item.createdAt,
  );

  @override
  Future<PageResult<AppNotification>> getNotifications({
    required int page,
    required int size,
  }) {
    listRequests.add((page: page, size: size));
    return _answer(
      () => PageResult(
        content: notifications.skip(page * size).take(size).toList(),
        page: page,
        totalPages: (notifications.length / size).ceil(),
      ),
    );
  }

  @override
  Future<int> getUnreadCount() {
    countRequests++;
    return _answer(
      () => unreadCount ?? notifications.where((item) => !item.isRead).length,
      countError,
    );
  }

  @override
  Future<AppNotification> markRead(int id) {
    readIds.add(id);
    return _answer(() {
      notifications = [
        for (final item in notifications) item.id == id ? _read(item) : item,
      ];
      return notifications.firstWhere((item) => item.id == id);
    }, writeError);
  }

  @override
  Future<void> markAllRead() {
    readAllCount++;
    return _answer(
      () => notifications = [for (final item in notifications) _read(item)],
      writeError,
    );
  }

  @override
  Future<void> delete(int id) {
    deletedIds.add(id);
    return _answer(
      () => notifications = [
        for (final item in notifications)
          if (item.id != id) item,
      ],
      writeError,
    );
  }

  @override
  Future<void> deleteRead() {
    deleteReadCount++;
    return _answer(
      () => notifications = [
        for (final item in notifications)
          if (!item.isRead) item,
      ],
      writeError,
    );
  }
}
