// P10 – Duyuru repository arayüzü, P13 – yayınlama, düzenleme, silme
import 'package:borsalig_mobile/models/announcement.dart';
import 'package:borsalig_mobile/models/announcement_request.dart';
import 'package:borsalig_mobile/models/page_result.dart';

abstract interface class IAnnouncementRepository {
  /// Yeniden eskiye.
  Future<PageResult<Announcement>> getAnnouncements({
    required int page,
    required int size,
  });

  Future<Announcement> createAnnouncement(AnnouncementRequest request);

  /// Yazanı ve yayın zamanı değişmez.
  Future<Announcement> updateAnnouncement(int id, AnnouncementRequest request);

  Future<void> deleteAnnouncement(int id);
}
