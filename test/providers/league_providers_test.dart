// P07 – Lig provider testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/league_detail.dart';
import 'package:borsalig_mobile/models/league_request.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/providers/league_providers.dart';
import 'package:borsalig_mobile/providers/order_providers.dart';
import 'package:borsalig_mobile/providers/portfolio_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_backend.dart';
import '../support/fake_settings_storage.dart';
import '../support/test_league_data.dart';
import '../support/test_portfolio_data.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');
const _started = ApiException(status: 422, message: 'Lig başladı');
const _seconds = Duration(seconds: 1);

final _request = LeagueRequest(
  name: 'Kış Ligi',
  startingBalance: 50000,
  startAt: DateTime(2027, 1, 4, 10),
  endAt: DateTime(2027, 1, 29, 18),
  marketCodes: const ['BIST'],
);

void main() {
  late FakeBackend backend;
  late ProviderContainer container;

  void providerTest(
    String name,
    Future<void> Function(WidgetTester tester) body,
  ) => testWidgets(name, (tester) async {
    backend = FakeBackend();
    backend.leagues.leagues = [league(campusId, status: 'ACTIVE')];
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        settingsStorageProvider.overrideWithValue(
          FakeSettingsStorage(refreshSeconds: 5),
        ),
        ...backend.overrides,
      ],
    );
    try {
      await body(tester);
    } finally {
      container.dispose();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    }
  });

  Future<void> settle(WidgetTester tester) async {
    await tester.pump(Duration.zero);
    await tester.pump(Duration.zero);
  }

  Future<ProviderSubscription<Object?>> open(WidgetTester tester) async {
    final screen = container.listen(leagueDetailProvider(campusId), (_, _) {});
    await settle(tester);
    return screen;
  }

  AsyncValue<LeagueDetail> shown() =>
      container.read(leagueDetailProvider(campusId));

  /// Lig ve sıralama için atılan istek sayısı.
  (int, int) requests() => (
    backend.leagues.detailRequests.length,
    backend.leagues.rankingRequests.length,
  );

  void setStatus(String status) =>
      backend.leagues.replace(league(campusId, status: status));

  group('Lig detayının yenilenmesi', () {
    providerTest('FR-LGE-13 süren ligde lig ve sıralama her turda birlikte '
        'okunur', (tester) async {
      await open(tester);
      expect(requests(), (1, 1));
      expect(shown().requireValue.resultsReady, isFalse);

      backend.leagues.ranking = [rank(1, name: 'Mert Yıldız')];
      await tester.pump(_seconds * 5);
      expect(requests(), (2, 2));
      expect(shown().requireValue.ranking.single.displayName, 'Mert Yıldız');
      await tester.pump(_seconds * 5);
      expect(requests(), (3, 3));
    });

    providerTest('FR-LGE-13 ekran gizliyken ve uygulama arkadayken istek '
        'atılmaz', (tester) async {
      final screen = await open(tester);
      screen.pause();
      await tester.pump(const Duration(minutes: 1));
      expect(requests(), (1, 1));
      screen.resume();
      await settle(tester);
      expect(requests(), (2, 2));

      container.listen(appActiveProvider, (_, _) {});
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await tester.pump(const Duration(minutes: 1));
      expect(requests(), (2, 2));
    });

    providerTest('FR-LGE-13 sıralama okunamazsa son veri kalır, sonraki turda '
        'yeniden denenir', (tester) async {
      await open(tester);
      backend.leagues
        ..rankingError = _offline
        ..ranking = const [];
      setStatus('FINISHED');
      await tester.pump(_seconds * 5);
      expect((shown().hasError, shown().hasValue), (true, true));
      // Lig okundu ama sıralama okunamadı: ikisi de alınmamış sayılır.
      expect(shown().requireValue.league.isActive, isTrue);
      expect(shown().requireValue.ranking, ranking);

      backend.leagues
        ..rankingError = null
        ..ranking = ranking;
      setStatus('ACTIVE');
      await tester.pump(_seconds * 5);
      expect(shown().hasError, isFalse);
    });

    providerTest('FR-LGE-14 başlamamış lig periyodik okunmaz, ekrana dönünce '
        've elle okunur', (tester) async {
      setStatus('PENDING');
      final screen = await open(tester);
      await tester.pump(const Duration(minutes: 5));
      expect(requests(), (1, 1));

      screen.pause();
      await tester.pump(_seconds * 5);
      screen.resume();
      await settle(tester);
      expect(requests(), (2, 2));

      // Aşağı çekme lig başladığını görür, periyodik okuma da başlar.
      setStatus('ACTIVE');
      unawaited(
        container.read(leagueDetailProvider(campusId).notifier).refresh(),
      );
      await settle(tester);
      expect(requests(), (3, 3));
      await tester.pump(_seconds * 5);
      expect(requests(), (4, 4));
    });
  });

  group('Biten lig', () {
    providerTest('FR-LGE-16 açılışta bitmiş ligin sonucu hemen kesindir', (
      tester,
    ) async {
      setStatus('FINISHED');
      await open(tester);
      expect(shown().requireValue.resultsReady, isTrue);
      expect(shown().requireValue.winner!.displayName, 'Zeynep Arslan');
      await tester.pump(const Duration(minutes: 5));
      expect(requests(), (1, 1));
    });

    providerTest('FR-LGE-16 ekran açıkken biten lig 10 saniye sonra bir kez '
        'daha okunur, sonra durur', (tester) async {
      await open(tester);
      setStatus('FINISHED');
      await tester.pump(_seconds * 5);
      expect(requests(), (2, 2));
      expect(shown().requireValue.league.isFinished, isTrue);
      expect(shown().requireValue.resultsReady, isFalse);

      // 10 saniye dolmadan istek yok, dolunca sıradaki turda okunur.
      await tester.pump(_seconds * 9);
      expect(requests(), (2, 2));
      backend.leagues.ranking = [rank(1, name: 'Elif Demir')];
      await tester.pump(_seconds * 6);
      expect(requests(), (3, 3));
      expect(shown().requireValue.resultsReady, isTrue);
      expect(shown().requireValue.winner!.displayName, 'Elif Demir');

      await tester.pump(const Duration(minutes: 5));
      expect(requests(), (3, 3));
    });

    providerTest('FR-LGE-16 son okuma hata alırsa sonraki turda yeniden '
        'denenir', (tester) async {
      await open(tester);
      setStatus('FINISHED');
      await tester.pump(_seconds * 5);
      await tester.pump(_seconds * 9);
      backend.leagues.error = _offline;
      await tester.pump(_seconds * 6);
      expect(requests(), (3, 3));
      expect(shown().hasError, isTrue);
      expect(shown().requireValue.resultsReady, isFalse);

      backend.leagues.error = null;
      await tester.pump(_seconds * 5);
      expect(requests(), (4, 4));
      expect(shown().requireValue.resultsReady, isTrue);
    });

    providerTest('FR-LGE-16 10 saniye dolmadan elle okunan sıralama kesin '
        'sayılmaz', (tester) async {
      await open(tester);
      setStatus('FINISHED');
      await tester.pump(_seconds * 5);
      unawaited(
        container.read(leagueDetailProvider(campusId).notifier).refresh(),
      );
      await settle(tester);
      expect(requests(), (3, 3));
      expect(shown().requireValue.resultsReady, isFalse);

      // Süre elle okumayla baştan başlamaz.
      await tester.pump(_seconds * 15);
      expect(shown().requireValue.resultsReady, isTrue);
    });

    providerTest('FR-LGE-16 bitişten sonra gizlenen ekran dönünce son okumayı '
        'yapar', (tester) async {
      final screen = await open(tester);
      setStatus('FINISHED');
      await tester.pump(_seconds * 5);
      screen.pause();
      await tester.pump(const Duration(minutes: 1));
      expect(requests(), (2, 2));

      screen.resume();
      await settle(tester);
      expect(requests(), (3, 3));
      expect(shown().requireValue.resultsReady, isTrue);
      await tester.pump(const Duration(minutes: 1));
      expect(requests(), (3, 3));
    });

    providerTest('FR-LGE-16 beklerken provider yeniden kurulursa sonuç erken '
        'kesinleşmez', (tester) async {
      await open(tester);
      setStatus('FINISHED');
      await tester.pump(_seconds * 5);
      container.invalidate(leagueDetailProvider(campusId));
      await settle(tester);
      expect(requests(), (3, 3));
      expect(shown().requireValue.resultsReady, isFalse);
      await tester.pump(_seconds * 15);
      expect(shown().requireValue.resultsReady, isTrue);

      // Kesinleşen sonuç yeniden okumada geri alınmaz.
      container.invalidate(leagueDetailProvider(campusId));
      await settle(tester);
      expect(shown().requireValue.resultsReady, isTrue);
    });
  });

  group('Yazma işlemleri', () {
    /// Ekranda olabilecek her şeyi açar.
    Future<void> openAll(
      WidgetTester tester, {
      String status = 'PENDING',
    }) async {
      setStatus(status);
      backend.portfolios.portfolios = [personal, campusLeague];
      container
        ..listen(leaguesProvider(LeagueScope.mine), (_, _) {})
        ..listen(leaguesProvider(LeagueScope.all), (_, _) {})
        ..listen(portfoliosProvider, (_, _) {})
        ..listen(portfolioProvider(21), (_, _) {})
        ..listen(ordersProvider((portfolioId: 21, status: null)), (_, _) {});
      await open(tester);
    }

    /// Lig listeleri, detay, portföy listesi, portföy, emirler: kaç kez okundu.
    List<int> counts() => [
      backend.leagues.listRequests.length,
      backend.leagues.detailRequests.length,
      backend.portfolios.listRequests,
      backend.portfolios.detailRequests.length,
      backend.orders.listRequests.length,
    ];

    LeagueActions actions() => container.read(leagueActionsProvider);

    providerTest('FR-LGE-01 kurunca listeler ve portföy listesi yenilenir', (
      tester,
    ) async {
      await openAll(tester);
      expect(counts(), [2, 1, 1, 1, 1]);
      expect(await actions().create(_request), 501);
      await settle(tester);
      expect(counts(), [4, 1, 2, 1, 1]);
    });

    providerTest('FR-LGE-03 katılınca listeler ve portföy listesi yenilenir', (
      tester,
    ) async {
      await openAll(tester);
      expect(await actions().join('KMP7X4QA'), campusId);
      await settle(tester);
      expect(counts(), [4, 1, 2, 1, 1]);
    });

    providerTest('FR-LGE-07 düzenleyince detay da yenilenir', (tester) async {
      await openAll(tester);
      await actions().update(campusId, _request);
      await settle(tester);
      expect(counts(), [4, 2, 2, 1, 1]);
      expect(shown().requireValue.league.name, 'Kış Ligi');
    });

    providerTest('FR-LGE-09 üye çıkarınca detay ve listeler yenilenir', (
      tester,
    ) async {
      await openAll(tester);
      await actions().removeMember(campusId, 15);
      await settle(tester);
      expect(counts(), [4, 2, 1, 1, 1]);
      expect(shown().requireValue.league.inviteCode, 'YENI2345');
    });

    providerTest('FR-LGE-21 silinen ligin detayı yeniden istenmez', (
      tester,
    ) async {
      await openAll(tester);
      await actions().delete(campusId);
      await settle(tester);
      expect(counts(), [4, 1, 2, 1, 1]);
    });

    providerTest('FR-LGE-22 başlamadan ayrılınca detay yeniden istenmez', (
      tester,
    ) async {
      await openAll(tester);
      await actions().leave(shown().requireValue.league);
      await settle(tester);
      expect(counts(), [4, 1, 2, 1, 1]);
    });

    providerTest('FR-LGE-23 süren ligden ayrılınca portföy ve emirler de '
        'yenilenir', (tester) async {
      await openAll(tester, status: 'ACTIVE');
      await actions().leave(shown().requireValue.league);
      await settle(tester);
      expect(counts(), [4, 2, 2, 2, 2]);
      expect(shown().requireValue.league.hasLeft, isTrue);
    });

    providerTest('FR-LGE-08 başlamış ligde ret gelince listeler ve detay '
        'yenilenir', (tester) async {
      await openAll(tester);
      backend.leagues.writeError = _started;
      for (final (index, action) in [
        () => actions().update(campusId, _request),
        () => actions().delete(campusId),
        () => actions().removeMember(campusId, 15),
        () => actions().leave(league(campusId)),
      ].indexed) {
        await expectLater(action(), throwsA(_started));
        await settle(tester);
        expect(counts(), [4 + 2 * index, 2 + index, 1, 1, 1]);
      }
    });

    providerTest('FR-LGE-02 alan hatasında hiçbir şey yeniden okunmaz', (
      tester,
    ) async {
      await openAll(tester);
      backend.leagues.writeError = const ApiException(
        status: 400,
        message: 'Geçersiz istek',
      );
      await expectLater(
        actions().update(campusId, _request),
        throwsA(isA<ApiException>()),
      );
      await settle(tester);
      expect(counts(), [2, 1, 1, 1, 1]);
    });

    providerTest('FR-LGE-03 cevabı gelmeyen istek yinelenmez, listeler '
        'yenilenir', (tester) async {
      await openAll(tester);
      backend.leagues.writeError = _offline;
      await expectLater(actions().join('KMP7X4QA'), throwsA(_offline));
      await tester.pump(_seconds * 30);
      expect(backend.leagues.joined, ['KMP7X4QA']);
      expect(backend.leagues.listRequests, hasLength(4));
    });
  });

  group('Lig listesi', () {
    providerTest('FR-LGE-10 kapsam istekte yazılıdır, liste kendiliğinden '
        'yenilenmez', (tester) async {
      container
        ..listen(leaguesProvider(LeagueScope.mine), (_, _) {})
        ..listen(leaguesProvider(LeagueScope.all), (_, _) {});
      await tester.pump(const Duration(minutes: 5));
      expect(backend.leagues.listRequests, [
        (scope: 'mine', page: 0, size: 20),
        (scope: 'all', page: 0, size: 20),
      ]);
    });

    providerTest('FR-MOB-14 sonraki sayfa listenin altına eklenir', (
      tester,
    ) async {
      backend.leagues.leagues = manyLeagues(45);
      final all = leaguesProvider(LeagueScope.all);
      container.listen(all, (_, _) {});
      await settle(tester);
      expect(container.read(all).requireValue.hasMore, isTrue);
      await container.read(all.notifier).loadMore();
      await container.read(all.notifier).loadMore();
      final now = container.read(all).requireValue;
      expect((now.items.length, now.hasMore), (45, false));
    });
  });

  providerTest('FR-MOB-10 koşul yazmayan provider eskisi gibi yenilenir', (
    tester,
  ) async {
    container.listen(portfolioProvider(20), (_, _) {});
    await settle(tester);
    await tester.pump(_seconds * 5);
    await tester.pump(_seconds * 5);
    expect(backend.portfolios.detailRequests, hasLength(3));
  });
}
