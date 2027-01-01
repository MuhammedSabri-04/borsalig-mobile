// P10 – Rapor repository implementasyonu
import 'package:borsalig_mobile/models/report.dart';
import 'package:borsalig_mobile/repositories/report_repository.dart';
import 'package:borsalig_mobile/services/api_client.dart';

class ReportRepositoryImpl implements IReportRepository {
  ReportRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<Report> getReport() async {
    final data = await _api.get('/admin/reports');
    return Report.fromJson(data as Map<String, dynamic>);
  }
}
