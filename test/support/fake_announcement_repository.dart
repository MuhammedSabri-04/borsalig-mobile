// P10 – Testler için sahte duyuru repository'si, P13 – yazma işlemleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/announcement.dart';
import 'package:borsalig_mobile/models/announcement_request.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/repositories/announcement_repository.dart';

const announcementNotFound = ApiException(
  status: 404,
  code: '1002',
  message: 'Duyuru bulunamadı',
);

Announcement announcement(
  int id, {
  String title = 'Euro/TL eklendi',
  String body = 'EURTRY artık FX piyasasında işlem görüyor.',
  DateTime? updatedAt,
}) => Announcement(
  id: id,
  title: title,
  body: body,
  authorName: 'Barış Güneş',
  publishedAt: DateTime(2026, 12, 24, 9, 40),
  updatedAt: updatedAt,
);

/// Sayfalama testleri için [count] duyuru, yeniden eskiye.
List<Announcement> manyAnnouncements(int count) => [
  for (var id = count; id > 0; id--) announcement(id, title: 'Duyuru $id'),
];

/// Gelen istekleri kaydeder, yazma işlemlerini sahte duyurulara uygular.
/// [error] doluysa hata verir, [gate] doluysa test onu tamamlayana kadar cevap
/// vermez.
class FakeAnnouncementRepository implements IAnnouncementRepository {
  FakeAnnouncementRepository({List<Announcement>? announcements})
    : announcements = announcements ?? [];

  /// Yeniden eskiye.
  List<Announcement> announcements;
  ApiException? error;

  /// Sadece yazma işlemlerinin hatası.
  ApiException? writeError;
  Completer<void>? gate;

  /// Sadece yazma işlemlerini bekletir.
  Completer<void>? writeGate;

  final listRequests = <({int page, int size})>[];
  final created = <AnnouncementRequest>[];
  final updates = <(int, AnnouncementRequest)>[];
  final deletedIds = <int>[];

  /// [id] verilmişse ve duyuru yoksa 404.
  Future<T> _write<T>(T Function() value, [int? id]) async {
    final isMissing = id != null && !announcements.any((item) => item.id == id);
    final failure =
        writeError ?? error ?? (isMissing ? announcementNotFound : null);
    final answer = failure == null ? value() : null;
    await writeGate?.future;
    if (failure != null) throw failure;
    return answer as T;
  }

  @override
  Future<PageResult<Announcement>> getAnnouncements({
    required int page,
    required int size,
  }) async {
    listRequests.add((page: page, size: size));
    // Cevap istek anında belirlenir: test sonradan değiştirirse eski cevap gelir.
    final failure = error;
    final answer = PageResult(
      content: announcements.skip(page * size).take(size).toList(),
      page: page,
      totalPages: (announcements.length / size).ceil(),
    );
    await gate?.future;
    if (failure != null) throw failure;
    return answer;
  }

  @override
  Future<Announcement> createAnnouncement(AnnouncementRequest request) {
    created.add(request);
    return _write(() {
      final item = announcement(
        500 + created.length,
        title: request.title,
        body: request.body,
      );
      announcements = [item, ...announcements];
      return item;
    });
  }

  @override
  Future<Announcement> updateAnnouncement(int id, AnnouncementRequest request) {
    updates.add((id, request));
    return _write(() {
      final changed = announcement(
        id,
        title: request.title,
        body: request.body,
        updatedAt: DateTime(2026, 12, 25, 11),
      );
      announcements = [
        for (final item in announcements) item.id == id ? changed : item,
      ];
      return changed;
    }, id);
  }

  @override
  Future<void> deleteAnnouncement(int id) {
    deletedIds.add(id);
    return _write(
      () => announcements = [
        for (final item in announcements)
          if (item.id != id) item,
      ],
      id,
    );
  }
}
