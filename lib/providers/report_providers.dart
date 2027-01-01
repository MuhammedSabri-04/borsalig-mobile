// P10 – Rapor provider'ları
import 'package:borsalig_mobile/models/report.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/providers/periodic_refresh.dart';
import 'package:borsalig_mobile/repositories/impl/report_repository_impl.dart';
import 'package:borsalig_mobile/repositories/report_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final reportRepositoryProvider = Provider<IReportRepository>(
  (ref) => ReportRepositoryImpl(ref.watch(apiClientProvider)),
);

final reportProvider =
    AsyncNotifierProvider.autoDispose<ReportNotifier, Report>(
      ReportNotifier.new,
    );

class ReportNotifier extends AsyncNotifier<Report>
    with PeriodicRefresh<Report> {
  static const interval = Duration(seconds: 60);

  @override
  Future<Report> build() {
    refreshEvery(interval);
    return fetch();
  }

  @override
  Future<Report> fetch() => ref.read(reportRepositoryProvider).getReport();
}
