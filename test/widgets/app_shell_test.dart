// P04 – Alt menü testleri
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/route_guard.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/screens/menu/menu_screen.dart';
import 'package:borsalig_mobile/widgets/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_settings_storage.dart';
import '../support/pump_app.dart';
import '../support/pump_session.dart';
import '../support/test_users.dart';

const _portfolio = ShellTab(
  label: 'Portföy',
  icon: Icons.pie_chart_outline,
  anyOf: {Permissions.portfolioRead},
);

/// Ortasında yetki isteyen bir sekme bulunan çerçeve.
List<RouteBase> _routesWithPortfolio() {
  final routes = appRoutes();
  final shell = routes.removeLast() as StatefulShellRoute;
  return [
    ...routes,
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigation) => AppShell(
        shell: navigation,
        tabs: [shellTabs.first, _portfolio, shellTabs.last],
      ),
      branches: [
        shell.branches.first,
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/portfolio',
              metadata: const {
                RouteMeta.anyOf: {Permissions.portfolioRead},
              },
              builder: (context, state) =>
                  const Scaffold(body: Text('Portföy sayfası')),
            ),
          ],
        ),
        shell.branches.last,
      ],
    ),
  ];
}

void main() {
  Finder tab(String label) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );

  test('FR-MOB-09 sekme sayısı router\'daki dal sayısına eşittir', () {
    final shell = appRoutes().whereType<StatefulShellRoute>().single;
    expect(shell.branches, hasLength(shellTabs.length));
  });

  testWidgets('FR-MOB-09 sekmeler sayfaları açar', (tester) async {
    await pumpSession(tester, FakeAuthRepository(), savedToken: 'token-1');
    expect(find.byType(DashboardScreen), findsOneWidget);
    await tester.tap(tab('Menü'));
    await tester.pumpAndSettle();
    expect(find.byType(MenuScreen), findsOneWidget);
    expect(find.text('Elif Demir · Yatırımcı'), findsOneWidget);
  });

  testWidgets('FR-MOB-09 yetkisi olmayan kullanıcı sekmeyi görmez', (
    tester,
  ) async {
    await pumpSession(
      tester,
      FakeAuthRepository(user: viewer),
      savedToken: 'token-1',
      routes: _routesWithPortfolio(),
    );
    expect(tab('Portföy'), findsNothing);
    // Gizli sekme sırayı kaydırır, Menü yine Menü'yü açar.
    await tester.tap(tab('Menü'));
    await tester.pumpAndSettle();
    expect(find.byType(MenuScreen), findsOneWidget);
  });

  testWidgets('FR-MOB-13 geliştirici modunda gizli sekme görünür', (
    tester,
  ) async {
    await pumpSession(
      tester,
      FakeAuthRepository(user: viewer),
      savedToken: 'token-1',
      routes: _routesWithPortfolio(),
      settings: FakeSettingsStorage(developerMode: true),
    );
    await tester.tap(tab('Portföy'));
    await tester.pumpAndSettle();
    expect(find.text('Portföy sayfası'), findsOneWidget);
  });

  testWidgets('FR-MOB-05 açık sekmenin yetkisi kalkınca Ana sayfa açılır', (
    tester,
  ) async {
    final repository = FakeAuthRepository();
    final container = await pumpSession(
      tester,
      repository,
      savedToken: 'token-1',
      routes: _routesWithPortfolio(),
    );
    await tester.tap(tab('Portföy'));
    await tester.pumpAndSettle();
    expect(find.text('Portföy sayfası'), findsOneWidget);

    repository.user = viewer;
    await refreshPermissions(tester, container);
    expect(tab('Portföy'), findsNothing);
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text(noAccessMessage), findsOneWidget);
  });

  testWidgets('FR-MOB-09 geri tuşu önce Ana sayfa\'ya, oradan çıkışa gider', (
    tester,
  ) async {
    var exits = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.pop') exits++;
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpSession(tester, FakeAuthRepository(), savedToken: 'token-1');
    await tester.tap(tab('Menü'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(exits, 0);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(exits, 1);
  });

  testWidgets('NFR-MOB-01 600 dp ve üstünde yan menü açılır', (tester) async {
    await pumpSession(
      tester,
      FakeAuthRepository(),
      savedToken: 'token-1',
      size: const Size(599, 900),
    );
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    tester.view.physicalSize = const Size(600, 900);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsNothing);
    NavigationRail rail() => tester.widget(find.byType(NavigationRail));
    expect(rail().labelType, NavigationRailLabelType.all);

    tester.view.physicalSize = landscapePhone;
    await tester.pumpAndSettle();
    expect(rail().labelType, NavigationRailLabelType.none);
    double centerOf(IconData icon) => tester.getCenter(find.byIcon(icon)).dy;
    expect(
      centerOf(Icons.menu) - centerOf(Icons.home_outlined),
      greaterThanOrEqualTo(48),
      reason: 'etiketsiz öğenin dokunma alanı',
    );
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationRail),
        matching: find.byIcon(Icons.menu),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(MenuScreen), findsOneWidget);
  });

  testWidgets('FR-MOB-09 seçili sekmenin çizgisi sekmenin üstündedir', (
    tester,
  ) async {
    await pumpSession(tester, FakeAuthRepository(), savedToken: 'token-1');
    final line = find.descendant(
      of: find.byType(FractionallySizedBox),
      matching: find.byType(ColoredBox),
    );
    expect(tester.getRect(line).left, 0);
    await tester.tap(tab('Menü'));
    await tester.pumpAndSettle();
    final rect = tester.getRect(line);
    expect((rect.left, rect.width, rect.height), (195, 195, 3));
    expect(
      GoRouter.of(tester.element(find.byType(MenuScreen))).state.uri.path,
      Routes.menu,
    );
  });
}
