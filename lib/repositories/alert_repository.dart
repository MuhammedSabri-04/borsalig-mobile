// P08 – Alarm repository arayüzü
import 'package:borsalig_mobile/models/alert_request.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/models/price_alert.dart';

abstract interface class IAlertRepository {
  /// Yeniden eskiye.
  Future<PageResult<PriceAlert>> getAlerts({
    required int page,
    required int size,
  });

  Future<PriceAlert> createAlert(AlertRequest request);

  /// Tetiklenmiş alarm da silinir.
  Future<void> deleteAlert(int id);
}
