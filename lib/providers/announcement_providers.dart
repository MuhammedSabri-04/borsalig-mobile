// P10 – Duyuru provider'ları
import 'package:borsalig_mobile/models/announcement.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/providers/paged_notifier.dart';
import 'package:borsalig_mobile/providers/periodic_refresh.dart';
import 'package:borsalig_mobile/repositories/announcement_repository.dart';
import 'package:borsalig_mobile/repositories/impl/announcement_repository_impl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final announcementRepositoryProvider = Provider<IAnnouncementRepository>(
  (ref) => AnnouncementRepositoryImpl(ref.watch(apiClientProvider)),
);

/// Ana sayfadaki son duyurular.
final latestAnnouncementsProvider =
    AsyncNotifierProvider.autoDispose<
      LatestAnnouncementsNotifier,
      List<Announcement>
    >(LatestAnnouncementsNotifier.new);

class LatestAnnouncementsNotifier extends AsyncNotifier<List<Announcement>>
    with PeriodicRefresh<List<Announcement>> {
  static const interval = Duration(seconds: 60);
  static const count = 3;

  @override
  Future<List<Announcement>> build() {
    refreshEvery(interval);
    return fetch();
  }

  @override
  Future<List<Announcement>> fetch() async {
    final result = await ref
        .read(announcementRepositoryProvider)
        .getAnnouncements(page: 0, size: count);
    return result.content;
  }
}

/// Bütün duyurular, yeniden eskiye. Periyodik yenilenmez.
final announcementsProvider =
    AsyncNotifierProvider.autoDispose<
      AnnouncementsNotifier,
      PagedState<Announcement>
    >(AnnouncementsNotifier.new);

class AnnouncementsNotifier extends PagedNotifier<Announcement> {
  @override
  Future<PageResult<Announcement>> fetchPage(int page, int size) => ref
      .read(announcementRepositoryProvider)
      .getAnnouncements(page: page, size: size);

  @override
  Object idOf(Announcement item) => item.id;
}
