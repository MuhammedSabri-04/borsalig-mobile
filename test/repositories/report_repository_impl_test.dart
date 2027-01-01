// P10 – Rapor repository testleri
import 'package:borsalig_mobile/repositories/impl/report_repository_impl.dart';
import 'package:borsalig_mobile/services/api_client.dart';
import 'package:borsalig_mobile/services/token_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_http_adapter.dart';

void main() {
  test('FR-RPT-01 rapor tek istekle okunur', () async {
    final http = FakeHttpAdapter(
      (_) => okAnswer({
        'userCount': 47,
        'activeLeagueCount': 9,
        'todayTradeCount': 164,
        'todayVolume': 412680.00,
        'topInstruments': <Object>[],
        'volumeByMarket': <Object>[],
      }),
    );
    final repository = ReportRepositoryImpl(
      ApiClient(
        baseUrl: 'https://example.com/api/v1',
        tokenStorage: TokenStorage(),
        httpAdapter: http,
      ),
    );
    final report = await repository.getReport();
    expect(report.todayTradeCount, 164);
    final request = http.requests.single;
    expect((request.method, request.path), ('GET', '/admin/reports'));
  });
}
