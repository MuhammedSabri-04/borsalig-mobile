// P08 – İzleme listesi ve alarm provider testleri
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/alert_request.dart';
import 'package:borsalig_mobile/models/price_alert.dart';
import 'package:borsalig_mobile/providers/alert_providers.dart';
import 'package:borsalig_mobile/providers/watchlist_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_alert_repository.dart';
import '../support/fake_backend.dart';
import '../support/fake_watchlist_repository.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');

void main() {
  late FakeBackend backend;
  late ProviderContainer container;

  setUp(() {
    backend = FakeBackend();
    backend.watchlists.lists = [
      watchlist(5, 'Favoriler', ['THYAO', 'BTC']),
      watchlist(6, 'Uzun vade'),
    ];
    backend.alerts.alerts = [for (var id = 45; id > 0; id--) alert(id)];
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: backend.overrides,
    );
    addTearDown(container.dispose);
  });

  Future<List<String>> names() async => [
    for (final list in await container.read(watchlistsProvider.future))
      '${list.name} ${list.items.length}',
  ];

  test(
    'FR-WCH-02 her yazma işleminden sonra listeler yeniden okunur',
    () async {
      container.listen(watchlistsProvider, (_, _) {});
      final actions = container.read(watchlistActionsProvider);
      expect(await names(), ['Favoriler 2', 'Uzun vade 0']);

      final created = await actions.create('Kripto');
      expect(await names(), ['Favoriler 2', 'Uzun vade 0', 'Kripto 0']);
      await actions.rename(created.id, 'Coin');
      expect(await names(), ['Favoriler 2', 'Uzun vade 0', 'Coin 0']);
      await actions.addItem(6, 1);
      expect(await names(), ['Favoriler 2', 'Uzun vade 1', 'Coin 0']);
      await actions.delete(created.id);
      expect(await names(), ['Favoriler 2', 'Uzun vade 1']);
      expect(backend.watchlists.listRequests, 5);
    },
  );

  test('FR-WCH-06 çıkarma hata alınca fırlatılır, listeler yine '
      'okunur', () async {
    container.listen(watchlistsProvider, (_, _) {});
    await names();
    final actions = container.read(watchlistActionsProvider);
    await actions.removeItem(5, 1);
    expect(await names(), ['Favoriler 1', 'Uzun vade 0']);

    backend.watchlists.writeError = _offline;
    await expectLater(actions.removeItem(5, 11), throwsA(same(_offline)));
    expect(await names(), ['Favoriler 1', 'Uzun vade 0']);
    expect(backend.watchlists.listRequests, 3);
    expect(backend.watchlists.removed, [(5, 1), (5, 11)], reason: 'tek istek');
  });

  test('FR-ALR-01 alarm kurulunca liste baştan okunur', () async {
    container.listen(alertsProvider, (_, _) {});
    await container.read(alertsProvider.future);
    final created = await container
        .read(alertActionsProvider)
        .create(
          const AlertRequest(
            instrumentId: 11,
            condition: AlertCondition.below,
            targetPrice: 90000,
          ),
        );
    final list = await container.read(alertsProvider.future);
    expect(list.items.first.id, created.id);
    expect(list.items, hasLength(20));
    expect(backend.alerts.listRequests, hasLength(2));
  });

  test('FR-ALR-07 silme başarıda ve hatada listeyi yeniler', () async {
    container.listen(alertsProvider, (_, _) {});
    await container.read(alertsProvider.future);
    final actions = container.read(alertActionsProvider);
    await actions.delete(45);
    expect((await container.read(alertsProvider.future)).items.first.id, 44);

    await expectLater(actions.delete(45), throwsA(same(alertNotFound)));
    await container.read(alertsProvider.future);
    expect(backend.alerts.listRequests, hasLength(3));
  });

  test('FR-WCH-02 ekran kapalıyken yazma, listeyi boşuna okutmaz', () async {
    await container.read(watchlistActionsProvider).create('Kripto');
    await container.pump();
    expect(backend.watchlists.listRequests, 0);
  });
}
