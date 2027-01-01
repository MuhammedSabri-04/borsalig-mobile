// P04 – Router testleri, P06 – gerçek emir ve portföy sayfaları, P07 – ligler,
// P08 – izleme listeleri ve alarmlar, P15 – geçersiz oturum
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/route_guard.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/screens/alerts/alert_form_screen.dart';
import 'package:borsalig_mobile/screens/alerts/alerts_screen.dart';
import 'package:borsalig_mobile/screens/auth/login_screen.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/screens/leagues/join_league_screen.dart';
import 'package:borsalig_mobile/screens/leagues/league_detail_screen.dart';
import 'package:borsalig_mobile/screens/leagues/league_form_screen.dart';
import 'package:borsalig_mobile/screens/leagues/leagues_screen.dart';
import 'package:borsalig_mobile/screens/menu/menu_screen.dart';
import 'package:borsalig_mobile/screens/trading/order_result_screen.dart';
import 'package:borsalig_mobile/screens/trading/orders_screen.dart';
import 'package:borsalig_mobile/screens/watchlist/add_to_watchlist_screen.dart';
import 'package:borsalig_mobile/screens/watchlist/watchlists_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/fake_settings_storage.dart';
import '../../support/pump_session.dart';
import '../../support/test_league_data.dart';
import '../../support/test_portfolio_data.dart';
import '../../support/test_users.dart';

void main() {
  Future<(ProviderContainer, GoRouter, List<String>)> open(
    WidgetTester tester,
    FakeAuthRepository repository, {
    FakeSettingsStorage? settings,
  }) async {
    final backend = FakeBackend();
    backend.leagues.leagues = [league(campusId, role: 'OWNER')];
    final container = await pumpSession(
      tester,
      repository,
      savedToken: 'token-1',
      settings: settings,
      overrides: backend.overrides,
    );
    final messages = <String>[];
    container.listen(messageProvider, (_, m) => messages.add(m!.text));
    return (container, container.read(routerProvider), messages);
  }

  testWidgets('FR-MOB-08 yetkisiz sayfaya go ile gidilemez', (tester) async {
    final (_, router, messages) = await open(
      tester,
      FakeAuthRepository(user: viewer),
    );
    router.go(Routes.menu);
    await tester.pumpAndSettle();
    expect(find.byType(MenuScreen), findsOneWidget);

    router.go(Routes.orders);
    await tester.pumpAndSettle();
    expect(find.byType(OrdersScreen), findsNothing);
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text(noAccessMessage), findsOneWidget);
    expect(messages, [noAccessMessage]);
  });

  testWidgets('FR-MOB-08 yetkisiz sayfa push ile de açılmaz', (tester) async {
    final (_, router, messages) = await open(
      tester,
      FakeAuthRepository(user: viewer),
    );
    router.push(Routes.orders);
    await tester.pumpAndSettle();
    expect(find.byType(OrdersScreen), findsNothing);
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(messages, [noAccessMessage]);
  });

  for (final (name, openPage) in [
    ('go', (GoRouter router) => router.go(Routes.orders)),
    ('push', (GoRouter router) => router.push(Routes.orders)),
  ]) {
    testWidgets(
      'FR-MOB-08 $name ile açık sayfanın yetkisi kalkınca Ana sayfa',
      (tester) async {
        final repository = FakeAuthRepository();
        final (container, router, messages) = await open(tester, repository);
        openPage(router);
        await tester.pumpAndSettle();
        expect(find.byType(OrdersScreen), findsOneWidget);

        repository.user = viewer;
        await refreshPermissions(tester, container);
        expect(find.byType(OrdersScreen), findsNothing);
        expect(find.byType(DashboardScreen), findsOneWidget);
        expect(messages, [noAccessMessage], reason: 'tek mesaj');
        expect(router.canPop(), isFalse, reason: 'geri dönülemez');
      },
    );
  }

  testWidgets('FR-MOB-08 yetki değişmeyince açık sayfa yerinde kalır', (
    tester,
  ) async {
    final (container, router, messages) = await open(
      tester,
      FakeAuthRepository(),
    );
    router.push(Routes.orders);
    await tester.pumpAndSettle();
    await refreshPermissions(tester, container);
    expect(find.byType(OrdersScreen), findsOneWidget);
    expect(router.canPop(), isTrue, reason: 'sayfa geçmişi sıfırlanmaz');
    expect(messages, isEmpty);
  });

  testWidgets('FR-MOB-13 geliştirici modunda yetkisiz sayfa açılır', (
    tester,
  ) async {
    final (_, router, messages) = await open(
      tester,
      FakeAuthRepository(user: viewer),
      settings: FakeSettingsStorage(developerMode: true),
    );
    router.go(Routes.orders);
    await tester.pumpAndSettle();
    expect(find.byType(OrdersScreen), findsOneWidget);
    expect(messages, isEmpty);
  });

  testWidgets('FR-MOB-04 push ile açık sayfadayken oturum biterse Login', (
    tester,
  ) async {
    final (container, router, messages) = await open(
      tester,
      FakeAuthRepository(),
    );
    router.push(Routes.orders);
    await tester.pumpAndSettle();
    await container.read(authProvider.notifier).discardSession();
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(OrdersScreen), findsNothing);
    expect(router.canPop(), isFalse);
    expect(messages, isEmpty);
    expect(container.read(tokenStorageProvider).current, isNull);
  });

  for (final (name, code, answer, shown) in [
    ('pasifleştirilen', '1007', 'Hesabınız pasif', 'Hesabınız pasif'),
    (
      'silinen',
      '1005',
      'Kimlik doğrulaması gerekli',
      'Oturumun sona erdi, yeniden giriş yap',
    ),
  ]) {
    testWidgets('FR-AUTH-11 $name hesabın oturumu kapanır, Login sebebini '
        'yazar', (tester) async {
      final (container, router, messages) = await open(
        tester,
        FakeAuthRepository(),
      );
      container.read(apiClientProvider).onUnauthorized!(
        'token-1',
        ApiException(status: 401, code: code, message: answer),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(DashboardScreen), findsNothing);
      expect(router.canPop(), isFalse, reason: 'geri dönülemez');
      expect(find.text(shown), findsOneWidget);
      expect(messages, [shown], reason: 'tek mesaj');
      expect(container.read(tokenStorageProvider).current, isNull);
      expect(await const FlutterSecureStorage().readAll(), isEmpty);
    });
  }

  testWidgets('FR-PRT-08 İzleyici emir ve portföy sayfalarını açamaz', (
    tester,
  ) async {
    final (_, router, messages) = await open(
      tester,
      FakeAuthRepository(user: viewer),
    );
    final outcome = OrderOutcome(order: order(1), portfolioName: 'Portföy');
    for (final (path, extra) in [
      (Routes.portfolio, null),
      (Routes.orders, null),
      (Routes.trades, null),
      (Routes.order(1, OrderSide.buy), null),
      (Routes.orderResult, outcome),
    ]) {
      messages.clear();
      router.go(path, extra: extra);
      await tester.pumpAndSettle();
      expect(find.byType(DashboardScreen), findsOneWidget, reason: path);
      expect(router.state.uri.path, Routes.dashboard, reason: path);
      expect(messages, [noAccessMessage], reason: path);
    }
  });

  testWidgets('FR-TRD-18 emri verilmemiş sonuç sayfası Emirlerim\'e gider', (
    tester,
  ) async {
    final (_, router, messages) = await open(tester, FakeAuthRepository());
    router.go(Routes.orderResult);
    await tester.pumpAndSettle();
    expect(find.byType(OrderResultScreen), findsNothing);
    expect(find.byType(OrdersScreen), findsOneWidget);
    expect(messages, isEmpty);
  });

  final leaguePages = [
    (Routes.leagues, LeaguesScreen),
    (Routes.league(campusId), LeagueDetailScreen),
    (Routes.joinLeague, JoinLeagueScreen),
    (Routes.newLeague, LeagueFormScreen),
    (Routes.editLeague(campusId), LeagueFormScreen),
  ];

  testWidgets('FR-MOB-08 Yatırımcı beş lig sayfasını açar, join ve new id '
      'sanılmaz', (tester) async {
    final (_, router, messages) = await open(tester, FakeAuthRepository());
    for (final (path, screen) in leaguePages) {
      router.go(path);
      await tester.pumpAndSettle();
      expect(find.byType(screen), findsOneWidget, reason: path);
      expect(router.state.uri.path, path);
    }
    expect(messages, isEmpty);
  });

  testWidgets('FR-MOB-08 İzleyici ligleri görür, form sayfalarını açamaz', (
    tester,
  ) async {
    final (_, router, messages) = await open(
      tester,
      FakeAuthRepository(user: viewer),
    );
    for (final (index, (path, screen)) in leaguePages.indexed) {
      messages.clear();
      router.go(path);
      await tester.pumpAndSettle();
      final isAllowed = index < 2;
      expect(
        find.byType(isAllowed ? screen : DashboardScreen),
        findsOneWidget,
        reason: path,
      );
      expect(messages, isAllowed ? isEmpty : [noAccessMessage], reason: path);
    }
  });

  testWidgets('FR-MOB-08 LEAGUE_READ yoksa Ligler ve detay açılmaz', (
    tester,
  ) async {
    final (_, router, messages) = await open(
      tester,
      FakeAuthRepository(
        user: const User(
          id: 30,
          email: 'x@example.com',
          displayName: 'Yetkisiz',
          roleCode: 'VIEWER',
          permissions: {},
        ),
      ),
    );
    for (final path in [Routes.leagues, Routes.league(campusId)]) {
      messages.clear();
      router.go(path);
      await tester.pumpAndSettle();
      expect(find.byType(DashboardScreen), findsOneWidget, reason: path);
      expect(messages, [noAccessMessage], reason: path);
    }
  });

  final watchlistPages = [
    (Routes.watchlists, WatchlistsScreen),
    (Routes.addToWatchlist(1), AddToWatchlistScreen),
  ];
  final alertPages = [
    (Routes.alerts, AlertsScreen),
    (Routes.newAlert(1), AlertFormScreen),
  ];

  /// Sayfalar Yatırımcıda açılır, diğer üç rolde Ana sayfa ve mesaj görünür.
  Future<void> expectInvestorOnly(
    WidgetTester tester,
    List<(String, Type)> pages,
  ) async {
    for (final user in [investor, viewer, marketManager, admin]) {
      final (_, router, messages) = await open(
        tester,
        FakeAuthRepository(user: user),
      );
      for (final (path, screen) in pages) {
        final reason = '${user.roleCode} $path';
        final isAllowed = user == investor;
        messages.clear();
        unawaited(router.push(path));
        await tester.pumpAndSettle();
        expect(
          find.byType(isAllowed ? screen : DashboardScreen),
          findsOneWidget,
          reason: reason,
        );
        expect(
          messages,
          isAllowed ? isEmpty : [noAccessMessage],
          reason: reason,
        );
        if (router.canPop()) router.pop();
        await tester.pumpAndSettle();
      }
    }
  }

  testWidgets(
    'FR-WCH-08 izleme listesi sayfaları sadece Yatırımcıya '
    'açılır',
    (tester) => expectInvestorOnly(tester, watchlistPages),
  );

  testWidgets(
    'FR-ALR-09 alarm sayfaları sadece Yatırımcıya açılır',
    (tester) => expectInvestorOnly(tester, alertPages),
  );

  testWidgets('FR-MOB-08 sayfa açıkken WATCHLIST_MANAGE veya ALERT_MANAGE '
      'kalkarsa Ana sayfa', (tester) async {
    for (final (path, screen) in [...watchlistPages, ...alertPages]) {
      final repository = FakeAuthRepository();
      final (container, router, messages) = await open(tester, repository);
      unawaited(router.push(path));
      await tester.pumpAndSettle();
      expect(find.byType(screen), findsOneWidget, reason: path);

      repository.user = viewer;
      await refreshPermissions(tester, container);
      expect(find.byType(screen), findsNothing, reason: path);
      expect(find.byType(DashboardScreen), findsOneWidget, reason: path);
      expect(messages, [noAccessMessage], reason: path);
      // Ağaç boşaltılır: sonraki sayfa yeni oturumla açılır.
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
}
