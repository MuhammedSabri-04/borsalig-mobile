// P08 – Alarm repository implementasyonu
import 'package:borsalig_mobile/models/alert_request.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/models/price_alert.dart';
import 'package:borsalig_mobile/repositories/alert_repository.dart';
import 'package:borsalig_mobile/services/api_client.dart';

class AlertRepositoryImpl implements IAlertRepository {
  AlertRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<PageResult<PriceAlert>> getAlerts({
    required int page,
    required int size,
  }) async {
    final data = await _api.get('/alerts', query: {'page': page, 'size': size});
    return PageResult.fromJson(
      data as Map<String, dynamic>,
      PriceAlert.fromJson,
    );
  }

  @override
  Future<PriceAlert> createAlert(AlertRequest request) async {
    final data = await _api.post('/alerts', data: request.toJson());
    return PriceAlert.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteAlert(int id) => _api.delete('/alerts/$id');
}
