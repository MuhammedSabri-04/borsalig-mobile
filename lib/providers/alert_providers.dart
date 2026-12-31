// P08 – Alarm provider'ları
import 'package:borsalig_mobile/models/alert_request.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/models/price_alert.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/providers/paged_notifier.dart';
import 'package:borsalig_mobile/repositories/alert_repository.dart';
import 'package:borsalig_mobile/repositories/impl/alert_repository_impl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final alertRepositoryProvider = Provider<IAlertRepository>(
  (ref) => AlertRepositoryImpl(ref.watch(apiClientProvider)),
);

/// Kullanıcının alarmları, yeniden eskiye. Periyodik yenilenmez.
final alertsProvider =
    AsyncNotifierProvider.autoDispose<AlertsNotifier, PagedState<PriceAlert>>(
      AlertsNotifier.new,
    );

class AlertsNotifier extends PagedNotifier<PriceAlert> {
  @override
  Future<PageResult<PriceAlert>> fetchPage(int page, int size) =>
      ref.read(alertRepositoryProvider).getAlerts(page: page, size: size);

  @override
  Object idOf(PriceAlert item) => item.id;
}

/// Alarm kurma ve silme. Ekran kapansa da istek ve sonrasındaki yenileme
/// tamamlansın diye uygulamanın ömründedir.
final alertActionsProvider = Provider<AlertActions>(AlertActions.new);

class AlertActions {
  AlertActions(this._ref);

  final Ref _ref;

  IAlertRepository get _repository => _ref.read(alertRepositoryProvider);

  Future<PriceAlert> create(AlertRequest request) =>
      _send(() => _repository.createAlert(request));

  Future<void> delete(int id) => _send(() => _repository.deleteAlert(id));

  /// İsteği bir kez gönderir. Sonuç ne olursa olsun liste yeniden okunur:
  /// cevabı gelmeyen istek de yapılmış olabilir.
  Future<T> _send<T>(Future<T> Function() request) async {
    try {
      return await request();
    } finally {
      _ref.invalidate(alertsProvider);
    }
  }
}
