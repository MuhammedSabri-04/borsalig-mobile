// P03 – Yönlendirme, P04 – sayfa koruması ve sekmeler
import 'dart:async';

import 'package:borsalig_mobile/core/router/route_guard.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/providers/settings_providers.dart';
import 'package:borsalig_mobile/screens/auth/login_screen.dart';
import 'package:borsalig_mobile/screens/auth/register_screen.dart';
import 'package:borsalig_mobile/screens/auth/splash_screen.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/screens/menu/menu_screen.dart';
import 'package:borsalig_mobile/widgets/app_shell.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Router bir kez oluşur. Oturum değişince yenisi yapılmaz, yoksa açık
/// sayfaların geçmişi sıfırlanırdı.
final routerProvider = Provider<GoRouter>(
  (ref) => createRouter(ref, routes: appRoutes()),
);

/// Uygulamanın sayfaları. Yeni ekran kendi route'unu buraya ekler.
List<RouteBase> appRoutes() => [
  GoRoute(
    path: Routes.splash,
    builder: (context, state) => const SplashScreen(),
  ),
  GoRoute(path: Routes.login, builder: (context, state) => const LoginScreen()),
  GoRoute(
    path: Routes.register,
    builder: (context, state) => const RegisterScreen(),
  ),
  // Her dal bir sekmedir ve kendi sayfa geçmişini tutar. Sıra ve sayı
  // `shellTabs` ile aynı olmalıdır.
  StatefulShellRoute.indexedStack(
    builder: (context, state, shell) => AppShell(shell: shell),
    branches: [
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: Routes.dashboard,
            builder: (context, state) => const DashboardScreen(),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: Routes.menu,
            builder: (context, state) => const MenuScreen(),
          ),
        ],
      ),
    ],
  ),
];

/// Oturumu dinleyen ve her sayfayı [redirectFor] ile denetleyen router.
GoRouter createRouter(Ref ref, {required List<RouteBase> routes}) {
  Redirect? check(GoRouterState state) => redirectFor(
    auth: ref.read(authProvider),
    location: state.uri.path,
    anyOf: RouteMeta.anyOfOf(state),
    developerMode: ref.read(developerModeProvider),
  );

  final refresh = _RouterRefresh();
  final router = GoRouter(
    initialLocation: Routes.splash,
    routes: routes,
    refreshListenable: refresh,
    redirect: (context, state) {
      final redirect = check(state);
      final message = redirect?.message;
      if (message != null) {
        // Bu fonksiyon ekran çizilirken de çağrılabilir. O sırada provider
        // değiştirilemez, mesaj hemen ardından yazılır.
        scheduleMicrotask(() {
          if (ref.mounted) ref.read(messageProvider.notifier).show(message);
        });
      }
      return redirect?.path;
    },
  );

  ref.listen(authProvider, (_, _) {
    final isReady = router.routerDelegate.currentConfiguration.isNotEmpty;
    if (isReady && check(router.state) != null) {
      // `redirect`, `push` ile üste açılmış sayfayı yeniden denetlemez. O
      // sayfanın yoluna `go` ile gidilirse denetlenir ve yönlendirilir.
      router.go(router.state.uri.toString());
    } else {
      refresh.notify();
    }
  });
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
}

class _RouterRefresh extends ChangeNotifier {
  void notify() => notifyListeners();
}
