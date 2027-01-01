// P10 – Duyuru repository implementasyonu
import 'package:borsalig_mobile/models/announcement.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/repositories/announcement_repository.dart';
import 'package:borsalig_mobile/services/api_client.dart';

class AnnouncementRepositoryImpl implements IAnnouncementRepository {
  AnnouncementRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<PageResult<Announcement>> getAnnouncements({
    required int page,
    required int size,
  }) async {
    final data = await _api.get(
      '/announcements',
      query: {'page': page, 'size': size},
    );
    return PageResult.fromJson(
      data as Map<String, dynamic>,
      Announcement.fromJson,
    );
  }
}
