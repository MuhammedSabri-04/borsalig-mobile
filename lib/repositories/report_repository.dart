// P10 – Rapor repository arayüzü
import 'package:borsalig_mobile/models/report.dart';

abstract interface class IReportRepository {
  Future<Report> getReport();
}
