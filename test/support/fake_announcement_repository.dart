// P10 – Testler için sahte duyuru repository'si
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/announcement.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/repositories/announcement_repository.dart';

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

/// Gelen istekleri kaydeder. [error] doluysa hata verir, [gate] doluysa test
/// onu tamamlayana kadar cevap vermez.
class FakeAnnouncementRepository implements IAnnouncementRepository {
  FakeAnnouncementRepository({List<Announcement>? announcements})
    : announcements = announcements ?? [];

  /// Yeniden eskiye.
  List<Announcement> announcements;
  ApiException? error;
  Completer<void>? gate;

  final listRequests = <({int page, int size})>[];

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
}
