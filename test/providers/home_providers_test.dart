// P10 – Ana sayfa provider testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/home_leagues.dart';
import 'package:borsalig_mobile/models/league.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/providers/announcement_providers.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/providers/home_providers.dart';
import 'package:borsalig_mobile/providers/report_providers.dart';
import 'package:borsalig_mobile/providers/watchlist_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_announcement_repository.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_backend.dart';
import '../support/fake_watchlist_repository.dart';
import '../support/test_league_data.dart';
import '../support/test_users.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');
const _notFound = ApiException(status: 404, message: 'Lig bulunamadı');

void main() {
  late FakeBackend backend;
  late FakeAuthRepository auth;
  late ProviderContainer container;

  /// Oturumu açık [user] ile [body]'yi çalıştırır. Zamanlayıcılar için
  /// `testWidgets` gerekir.
  void providerTest(
    String name,
    Future<void> Function(WidgetTester tester) body, {
    User user = investor,
  }) => testWidgets(name, (tester) async {
    FlutterSecureStorage.setMockInitialValues({'auth_token': 'token-1'});
    backend = FakeBackend();
    auth = FakeAuthRepository(user: user);
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        ...backend.overrides,
      ],
    );
    container.listen(authProvider, (_, _) {});
    await tester.pump();
    await tester.pump();
    expect(container.read(authProvider), isA<SignedIn>());
    try {
      await body(tester);
    } finally {
      container.dispose();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    }
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.pump(Duration.zero);
    }
  }

  Future<AsyncValue<HomeLeagues>> read(WidgetTester tester) async {
    container.listen(homeLeaguesProvider, (_, _) {});
    await settle(tester);
    return container.read(homeLeaguesProvider);
  }

  League active(int id, {DateTime? leftAt}) =>
      league(id, name: 'Lig $id', status: 'ACTIVE', leftAt: leftAt);

  List<int> shown(AsyncValue<HomeLeagues> value) => [
    for (final item in value.requireValue.active) item.league.id,
  ];

  group('Lig seçimi', () {
    providerTest('FR-LGE-10 sadece devam eden ve ayrılınmamış ligler '
        'alınır', (tester) async {
      backend.leagues.leagues = [
        league(7, status: 'PENDING'),
        active(6),
        active(5, leftAt: DateTime(2027, 1, 5)),
        league(4, status: 'FINISHED'),
        active(3),
        league(2, status: 'ACTIVE', role: null),
      ];
      final value = await read(tester);
      expect(shown(value), [6, 3]);
      expect(value.requireValue.recent, isEmpty);
      expect(backend.leagues.listRequests, [
        (scope: 'mine', page: 0, size: 20),
      ]);
      expect(backend.leagues.rankingRequests, [6, 3]);
      expect(backend.leagues.detailRequests, isEmpty);
    });

    providerTest('FR-LGE-12 dört devam eden ligde üç sıralama istenir', (
      tester,
    ) async {
      backend.leagues.leagues = [for (var id = 4; id > 0; id--) active(id)];
      final value = await read(tester);
      expect(shown(value), [4, 3, 2]);
      expect(backend.leagues.rankingRequests, [4, 3, 2]);
    });

    providerTest('FR-LGE-12 kullanıcının satırı ve iki komşusu alınır', (
      tester,
    ) async {
      backend.leagues.leagues = [active(4), active(3), active(2), active(1)];
      final me = rank(2, userId: investor.id);
      backend.leagues.rankings
        ..[4] = [rank(1), me, rank(3)]
        ..[3] = [me, rank(2)]
        ..[2] = [rank(1), me];
      final [middle, first, last] = (await read(tester)).requireValue.active;
      expect((middle.above?.rank, middle.me, middle.below?.rank), (1, me, 3));
      expect((first.above, first.below?.rank), (null, 2));
      expect((last.above?.rank, last.below), (1, null));
    });

    providerTest('FR-LGE-12 ligde tek olan kullanıcının komşusu yoktur', (
      tester,
    ) async {
      backend.leagues.leagues = [active(1)];
      backend.leagues.ranking = [rank(1, userId: investor.id)];
      final only = (await read(tester)).requireValue.active.single;
      expect((only.above, only.below), (null, null));
    });

    providerTest('FR-LGE-12 o arada silinen veya kullanıcının çıkarıldığı lig '
        'atlanır', (tester) async {
      backend.leagues.leagues = [active(3), active(2), active(1)];
      backend.leagues.rankingErrors[3] = _notFound;
      backend.leagues.rankings[2] = [rank(1), rank(2)];
      expect(shown(await read(tester)), [1]);
    });

    providerTest('NFR-MOB-02 sıralamanın başka hatası bölümün hatasıdır', (
      tester,
    ) async {
      backend.leagues.leagues = [active(2), active(1)];
      backend.leagues.rankingErrors[1] = _offline;
      final value = await read(tester);
      expect((value.error, value.hasValue), (_offline, false));
    });

    providerTest(
      'FR-LGE-10 lige katılamayan kullanıcıya en yeni üç lig '
      'gelir',
      user: viewer,
      (tester) async {
        backend.leagues.leagues = manyLeagues(5);
        final value = (await read(tester)).requireValue;
        expect([for (final item in value.recent) item.id], [5, 4, 3]);
        expect(value.active, isEmpty);
        expect(backend.leagues.listRequests, [
          (scope: 'all', page: 0, size: 3),
        ]);
        expect(backend.leagues.rankingRequests, isEmpty);
      },
    );

    providerTest('FR-MOB-07 oturum kapanınca lig istenmez', (tester) async {
      await read(tester);
      await container.read(authProvider.notifier).discardSession();
      await settle(tester);
      expect(container.read(homeLeaguesProvider).requireValue.active, isEmpty);
      expect(backend.leagues.listRequests, hasLength(1));
    });

    providerTest('FR-MOB-06 lig yetkisi değişince baştan okunur, başka '
        'yetkide okunmaz', (tester) async {
      await read(tester);
      User withCodes(Set<String> codes) => User(
        id: investor.id,
        email: investor.email,
        displayName: investor.displayName,
        roleCode: investor.roleCode,
        permissions: codes,
      );
      auth.user = withCodes(
        {...investor.permissions, ...viewer.permissions}
          ..remove('ALERT_MANAGE'),
      );
      await container.read(authProvider.notifier).refreshUser();
      await settle(tester);
      expect(backend.leagues.listRequests, hasLength(1));

      auth.user = withCodes(viewer.permissions);
      await container.read(authProvider.notifier).refreshUser();
      await settle(tester);
      expect(backend.leagues.listRequests.last.scope, 'all');

      // Bölüm kapanana kadar bir an daha dinlenir, o arada istek gitmez.
      final requests = backend.leagues.listRequests.length;
      auth.user = withCodes(const {});
      await container.read(authProvider.notifier).refreshUser();
      await settle(tester);
      expect(backend.leagues.listRequests, hasLength(requests));
    });
  });

  group('Yenileme', () {
    providerTest('FR-MOB-10 ana sayfanın verileri 60 saniyede bir okunur', (
      tester,
    ) async {
      container
        ..listen(homeLeaguesProvider, (_, _) {})
        ..listen(watchlistsProvider, (_, _) {})
        ..listen(latestAnnouncementsProvider, (_, _) {})
        ..listen(reportProvider, (_, _) {});
      await settle(tester);
      List<int> requests() => [
        backend.leagues.listRequests.length,
        backend.watchlists.listRequests,
        backend.announcements.listRequests.length,
        backend.reports.requests,
      ];
      expect(requests(), [1, 1, 1, 1]);
      await tester.pump(const Duration(seconds: 59));
      expect(requests(), [1, 1, 1, 1]);
      await tester.pump(const Duration(seconds: 1));
      expect(requests(), [2, 2, 2, 2]);

      for (final lifecycle in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(lifecycle);
      }
      await tester.pump(const Duration(seconds: 120));
      expect(requests(), [2, 2, 2, 2], reason: 'arkadayken istek yok');
      for (final lifecycle in [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(lifecycle);
      }
      await settle(tester);
      expect(requests(), [3, 3, 3, 3], reason: 'öne gelince bir kez');
    });

    providerTest('FR-WCH-06 süren okuma, değişen listenin üstüne eskisini '
        'yazmaz', (tester) async {
      backend.watchlists.lists = [
        watchlist(5, 'Favoriler', ['THYAO', 'BTC']),
      ];
      container.listen(watchlistsProvider, (_, _) {});
      await settle(tester);
      final late = backend.watchlists.gate = Completer<void>();
      await tester.pump(WatchlistsNotifier.interval);
      backend.watchlists.gate = null;

      await container.read(watchlistActionsProvider).removeItem(5, 1);
      await settle(tester);
      late.complete();
      await settle(tester);
      final items = container
          .read(watchlistsProvider)
          .requireValue
          .single
          .items;
      expect([for (final item in items) item.symbol], ['BTC']);
    });
  });

  providerTest('FR-ANN-01 ana sayfa son üç duyuruyu, liste sayfayı okur', (
    tester,
  ) async {
    backend.announcements.announcements = manyAnnouncements(25);
    container
      ..listen(latestAnnouncementsProvider, (_, _) {})
      ..listen(announcementsProvider, (_, _) {});
    await settle(tester);
    final latest = container.read(latestAnnouncementsProvider).requireValue;
    expect([for (final item in latest) item.id], [25, 24, 23]);
    await container.read(announcementsProvider.notifier).loadMore();
    final all = container.read(announcementsProvider).requireValue;
    expect((all.items.length, all.hasMore), (25, false));
    expect(backend.announcements.listRequests, [
      (page: 0, size: 3),
      (page: 0, size: 20),
      (page: 1, size: 20),
    ]);
  });
}
