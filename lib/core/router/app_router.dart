// P03 – Yönlendirme
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/screens/auth/splash_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Hangi yolda hangi ekranın açılacağı. Giriş ve yetki koruması P04'te.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: Routes.splash,
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
