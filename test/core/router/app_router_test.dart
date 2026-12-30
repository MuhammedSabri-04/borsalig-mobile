// P04 – Router testleri, P06 – gerçek emir ve portföy sayfaları
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/route_guard.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/screens/auth/login_screen.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/screens/menu/menu_screen.dart';
import 'package:borsalig_mobile/screens/trading/order_result_screen.dart';
import 'package:borsalig_mobile/screens/trading/orders_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/fake_settings_storage.dart';
import '../../support/pump_session.dart';
import '../../support/test_portfolio_data.dart';
import '../../support/test_users.dart';

void main() {
  Future<(ProviderContainer, GoRouter, List<String>)> open(
    WidgetTester tester,
    FakeAuthRepository repository, {
    FakeSettingsStorage? settings,
  }) async {
    final container = await pumpSession(
      tester,
      repository,
      savedToken: 'token-1',
      settings: settings,
      overrides: FakeBackend().overrides,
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
}
