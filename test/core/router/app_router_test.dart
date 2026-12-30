// P04 – Router testleri
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/route_guard.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/screens/auth/login_screen.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/screens/menu/menu_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_settings_storage.dart';
import '../../support/pump_session.dart';
import '../../support/test_users.dart';

void main() {
  /// Uygulamanın sayfalarına emir yetkisi isteyen bir deneme sayfası ekler.
  List<RouteBase> routesWithOrders() => [
    ...appRoutes(),
    GoRoute(
      path: '/orders',
      metadata: const {
        RouteMeta.anyOf: {Permissions.orderCreate},
      },
      builder: (context, state) => const Scaffold(body: Text('Emir sayfası')),
    ),
  ];

  Future<(ProviderContainer, GoRouter, List<String>)> open(
    WidgetTester tester,
    FakeAuthRepository repository, {
    FakeSettingsStorage? settings,
  }) async {
    final container = await pumpSession(
      tester,
      repository,
      savedToken: 'token-1',
      routes: routesWithOrders(),
      settings: settings,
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

    router.go('/orders');
    await tester.pumpAndSettle();
    expect(find.text('Emir sayfası'), findsNothing);
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text(noAccessMessage), findsOneWidget);
    expect(messages, [noAccessMessage]);
  });

  testWidgets('FR-MOB-08 yetkisiz sayfa push ile de açılmaz', (tester) async {
    final (_, router, messages) = await open(
      tester,
      FakeAuthRepository(user: viewer),
    );
    router.push('/orders');
    await tester.pumpAndSettle();
    expect(find.text('Emir sayfası'), findsNothing);
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(messages, [noAccessMessage]);
  });

  for (final (name, openPage) in [
    ('go', (GoRouter router) => router.go('/orders')),
    ('push', (GoRouter router) => router.push('/orders')),
  ]) {
    testWidgets(
      'FR-MOB-08 $name ile açık sayfanın yetkisi kalkınca Ana sayfa',
      (tester) async {
        final repository = FakeAuthRepository();
        final (container, router, messages) = await open(tester, repository);
        openPage(router);
        await tester.pumpAndSettle();
        expect(find.text('Emir sayfası'), findsOneWidget);

        repository.user = viewer;
        await refreshPermissions(tester, container);
        expect(find.text('Emir sayfası'), findsNothing);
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
    router.push('/orders');
    await tester.pumpAndSettle();
    await refreshPermissions(tester, container);
    expect(find.text('Emir sayfası'), findsOneWidget);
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
    router.go('/orders');
    await tester.pumpAndSettle();
    expect(find.text('Emir sayfası'), findsOneWidget);
    expect(messages, isEmpty);
  });

  testWidgets('FR-MOB-04 push ile açık sayfadayken oturum biterse Login', (
    tester,
  ) async {
    final (container, router, messages) = await open(
      tester,
      FakeAuthRepository(),
    );
    router.push('/orders');
    await tester.pumpAndSettle();
    await container.read(authProvider.notifier).discardSession();
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Emir sayfası'), findsNothing);
    expect(router.canPop(), isFalse);
    expect(messages, isEmpty);
    expect(container.read(tokenStorageProvider).current, isNull);
  });
}
