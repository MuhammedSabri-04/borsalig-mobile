// P10 – Duyuru repository arayüzü
import 'package:borsalig_mobile/models/announcement.dart';
import 'package:borsalig_mobile/models/page_result.dart';

abstract interface class IAnnouncementRepository {
  /// Yeniden eskiye.
  Future<PageResult<Announcement>> getAnnouncements({
    required int page,
    required int size,
  });
}
