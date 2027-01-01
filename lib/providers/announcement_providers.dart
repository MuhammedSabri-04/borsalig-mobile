// P10 – Duyuru provider'ları, P13 – duyuru yönetimi
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/announcement.dart';
import 'package:borsalig_mobile/models/announcement_request.dart';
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

/// Duyuru yayınlama, düzenleme ve silme. Ekran kapansa da istek ve sonrasındaki
/// yenileme tamamlansın diye uygulamanın ömründedir.
final announcementActionsProvider = Provider<AnnouncementActions>(
  AnnouncementActions.new,
);

/// Her işlem isteği bir kez gönderir, hata ekrana fırlatılır. Sonuç ne olursa
/// olsun duyurular yeniden okunur: cevabı gelmeyen istek de yapılmış olabilir
/// (M27).
class AnnouncementActions {
  AnnouncementActions(this._ref);

  final Ref _ref;

  IAnnouncementRepository get _repository =>
      _ref.read(announcementRepositoryProvider);

  Future<void> create(AnnouncementRequest request) =>
      _save(() => _repository.createAnnouncement(request));

  Future<void> update(int id, AnnouncementRequest request) =>
      _save(() => _repository.updateAnnouncement(id, request));

  Future<void> _save(Future<void> Function() request) async {
    try {
      await request();
    } finally {
      if (_openList case final list?) unawaited(list.reload());
      _ref.invalidate(latestAnnouncementsProvider);
    }
  }

  /// Satırı backend'in cevabı kaldırır: silindiyse veya başkası zaten silmişse
  /// (404).
  Future<void> delete(Announcement announcement) async {
    try {
      await _repository.deleteAnnouncement(announcement.id);
      _removeRow(announcement);
    } on ApiException catch (e) {
      if (e.status == 404) _removeRow(announcement);
      if (e.isNetwork) {
        if (_openList case final list?) unawaited(list.reload());
      }
      rethrow;
    } finally {
      _ref.invalidate(latestAnnouncementsProvider);
    }
  }

  void _removeRow(Announcement announcement) {
    if (_openList case final list?) unawaited(list.removeItem(announcement));
  }

  /// Duyuru listesi açıksa o, değilse null.
  AnnouncementsNotifier? get _openList =>
      _ref.read(announcementsProvider.exists)
      ? _ref.read(announcementsProvider.notifier)
      : null;
}
