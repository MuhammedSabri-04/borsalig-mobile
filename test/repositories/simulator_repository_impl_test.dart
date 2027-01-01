// P13 – Simülatör repository testleri
import 'package:borsalig_mobile/models/market_event.dart';
import 'package:borsalig_mobile/repositories/impl/simulator_repository_impl.dart';
import 'package:borsalig_mobile/services/api_client.dart';
import 'package:borsalig_mobile/services/token_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_http_adapter.dart';

void main() {
  late FakeHttpAdapter http;
  late SimulatorRepositoryImpl repository;

  void answerWith(Object? data) {
    http = FakeHttpAdapter((_) => okAnswer(data));
    repository = SimulatorRepositoryImpl(
      ApiClient(
        baseUrl: 'https://example.com/api/v1',
        tokenStorage: TokenStorage(),
        httpAdapter: http,
      ),
    );
  }

  void expectSent(String method, String path, [Object? body]) {
    final request = http.requests.single;
    expect((request.method, request.path), (method, path));
    expect(request.data, body);
  }

  test('FR-SIM-10 simülatörün durumu okunur', () async {
    answerWith({'running': true, 'intervalSeconds': 5});
    final status = await repository.getStatus();
    expect((status.isRunning, status.intervalSeconds), (true, 5));
    expectSent('GET', '/admin/simulator');
  });

  test(
    'FR-SIM-09 durdurma ve başlatma gövdesizdir, yeni durum döner',
    () async {
      answerWith({'running': false, 'intervalSeconds': 5});
      expect((await repository.pause()).isRunning, isFalse);
      expectSent('POST', '/admin/simulator/pause');

      answerWith({'running': true, 'intervalSeconds': 5});
      expect((await repository.resume()).isRunning, isTrue);
      expectSent('POST', '/admin/simulator/resume');
    },
  );

  test(
    'FR-SIM-08 olay gövdesiyle gider, etkilenen varlık sayısı döner',
    () async {
      for (final affected in [2, 0]) {
        answerWith({'affectedInstruments': affected});
        final result = await repository.triggerEvent(
          const MarketEventRequest(
            target: MarketEventTarget.sector,
            targetId: 2,
            percent: -5,
          ),
        );
        expect(result, affected);
        expectSent('POST', '/admin/market-events', {
          'targetType': 'SECTOR',
          'targetId': 2,
          'percent': -5.0,
        });
      }
    },
  );
}
