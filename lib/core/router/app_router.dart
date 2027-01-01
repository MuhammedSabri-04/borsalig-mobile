// P03 – Yönlendirme, P04 – sayfa koruması ve sekmeler, P05 – piyasalar,
// P06 – emir ve portföy, P07 – ligler, P08 – izleme listeleri ve alarmlar,
// P09 – bildirimler, P10 – duyurular, profil ve ayarlar, P11 – kullanıcılar,
// P12 – roller, P13 – piyasa yönetimi, P14 – raporlar
import 'dart:async';

import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/router/route_guard.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/announcement.dart';
import 'package:borsalig_mobile/models/instrument.dart';
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/providers/settings_providers.dart';
import 'package:borsalig_mobile/screens/alerts/alert_form_screen.dart';
import 'package:borsalig_mobile/screens/alerts/alerts_screen.dart';
import 'package:borsalig_mobile/screens/announcements/announcement_screen.dart';
import 'package:borsalig_mobile/screens/announcements/announcements_screen.dart';
import 'package:borsalig_mobile/screens/auth/login_screen.dart';
import 'package:borsalig_mobile/screens/auth/register_screen.dart';
import 'package:borsalig_mobile/screens/auth/splash_screen.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/screens/leagues/join_league_screen.dart';
import 'package:borsalig_mobile/screens/leagues/league_detail_screen.dart';
import 'package:borsalig_mobile/screens/leagues/league_form_screen.dart';
import 'package:borsalig_mobile/screens/leagues/leagues_screen.dart';
import 'package:borsalig_mobile/screens/management/announcement_form_screen.dart';
import 'package:borsalig_mobile/screens/management/instrument_form_screen.dart';
import 'package:borsalig_mobile/screens/management/management_tab.dart';
import 'package:borsalig_mobile/screens/management/market_management_screen.dart';
import 'package:borsalig_mobile/screens/markets/instrument_detail_screen.dart';
import 'package:borsalig_mobile/screens/markets/markets_screen.dart';
import 'package:borsalig_mobile/screens/menu/menu_screen.dart';
import 'package:borsalig_mobile/screens/notifications/notifications_screen.dart';
import 'package:borsalig_mobile/screens/portfolio/portfolio_screen.dart';
import 'package:borsalig_mobile/screens/profile/change_password_screen.dart';
import 'package:borsalig_mobile/screens/profile/profile_screen.dart';
import 'package:borsalig_mobile/screens/reports/reports_screen.dart';
import 'package:borsalig_mobile/screens/roles/roles_screen.dart';
import 'package:borsalig_mobile/screens/settings/settings_screen.dart';
import 'package:borsalig_mobile/screens/trading/order_result_screen.dart';
import 'package:borsalig_mobile/screens/trading/order_screen.dart';
import 'package:borsalig_mobile/screens/trading/orders_screen.dart';
import 'package:borsalig_mobile/screens/users/user_detail_screen.dart';
import 'package:borsalig_mobile/screens/users/user_form_screen.dart';
import 'package:borsalig_mobile/screens/users/users_screen.dart';
import 'package:borsalig_mobile/screens/watchlist/add_to_watchlist_screen.dart';
import 'package:borsalig_mobile/screens/watchlist/watchlists_screen.dart';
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
  // Alt menüsüz sayfa: çerçevenin dışında durur, sekmenin üstüne açılır.
  GoRoute(
    path: Routes.instrumentPattern,
    builder: (context, state) => InstrumentDetailScreen(
      // Sayı olmayan yolda backend 404 döner, ekran "Kayıt bulunamadı" der.
      id: int.tryParse(state.pathParameters['id']!) ?? 0,
    ),
  ),
  GoRoute(
    path: Routes.orderPattern,
    metadata: const {
      RouteMeta.anyOf: {Permissions.orderCreate},
    },
    builder: (context, state) => OrderScreen(
      instrumentId: int.tryParse(state.pathParameters['id']!) ?? 0,
      side:
          OrderSide.fromCode(state.uri.queryParameters['side']) ??
          OrderSide.buy,
    ),
  ),
  GoRoute(
    path: Routes.orderResult,
    metadata: const {
      RouteMeta.anyOf: {Permissions.orderCreate},
    },
    // `extra`: önceki ekranın verdiği nesne. Adres elle açılırsa boştur.
    redirect: (context, state) =>
        state.extra is OrderOutcome ? null : Routes.orders,
    builder: (context, state) =>
        OrderResultScreen(outcome: state.extra! as OrderOutcome),
  ),
  GoRoute(
    path: Routes.orders,
    metadata: const {
      RouteMeta.anyOf: {Permissions.portfolioRead},
    },
    builder: (context, state) =>
        OrdersScreen(showTrades: state.uri.queryParameters['tab'] == 'trades'),
  ),
  // Lig formları alt menüsüzdür. Çerçeveden önce yazılırlar: sonra yazılsa
  // `join` ve `new`, lig detayının id'si sanılırdı.
  GoRoute(
    path: Routes.joinLeague,
    metadata: const {
      RouteMeta.anyOf: {Permissions.leagueJoin},
    },
    builder: (context, state) => const JoinLeagueScreen(),
  ),
  GoRoute(
    path: Routes.newLeague,
    metadata: const {
      RouteMeta.anyOf: {Permissions.leagueCreate},
    },
    builder: (context, state) => const LeagueFormScreen(),
  ),
  GoRoute(
    path: Routes.editLeaguePattern,
    metadata: const {
      RouteMeta.anyOf: {Permissions.leagueCreate},
    },
    builder: (context, state) => LeagueFormScreen(
      leagueId: int.tryParse(state.pathParameters['id']!) ?? 0,
    ),
  ),
  GoRoute(
    path: Routes.watchlists,
    metadata: const {
      RouteMeta.anyOf: {Permissions.watchlistManage},
    },
    builder: (context, state) => const WatchlistsScreen(),
  ),
  GoRoute(
    path: Routes.addToWatchlistPattern,
    metadata: const {
      RouteMeta.anyOf: {Permissions.watchlistManage},
    },
    builder: (context, state) => AddToWatchlistScreen(
      instrumentId: int.tryParse(state.pathParameters['id']!) ?? 0,
    ),
  ),
  GoRoute(
    path: Routes.alerts,
    metadata: const {
      RouteMeta.anyOf: {Permissions.alertManage},
    },
    builder: (context, state) => const AlertsScreen(),
  ),
  GoRoute(
    path: Routes.newAlertPattern,
    metadata: const {
      RouteMeta.anyOf: {Permissions.alertManage},
    },
    builder: (context, state) => AlertFormScreen(
      instrumentId: int.tryParse(state.pathParameters['id']!) ?? 0,
    ),
  ),
  GoRoute(
    path: Routes.users,
    metadata: const {
      RouteMeta.anyOf: {Permissions.userRead},
    },
    builder: (context, state) => const UsersScreen(),
  ),
  // Detaydan önce yazılır, yoksa `new` kullanıcının id'si sanılırdı.
  GoRoute(
    path: Routes.newUser,
    metadata: const {
      RouteMeta.anyOf: {Permissions.userCreate},
    },
    builder: (context, state) => const UserFormScreen(),
  ),
  GoRoute(
    path: Routes.userPattern,
    metadata: const {
      RouteMeta.anyOf: {Permissions.userRead},
    },
    builder: (context, state) =>
        UserDetailScreen(id: int.tryParse(state.pathParameters['id']!) ?? 0),
  ),
  GoRoute(
    path: Routes.roles,
    metadata: const {
      RouteMeta.anyOf: {Permissions.roleManage},
    },
    builder: (context, state) => const RolesScreen(),
  ),
  GoRoute(
    path: Routes.marketManagement,
    metadata: const {RouteMeta.anyOf: ManagementTab.pageCodes},
    builder: (context, state) => const MarketManagementScreen(),
  ),
  GoRoute(
    path: Routes.newInstrument,
    metadata: const {
      RouteMeta.anyOf: {Permissions.instrumentCreate},
    },
    builder: (context, state) => const InstrumentFormScreen(),
  ),
  // Düzenlenen kayıt listeden gelir. Adres elle açılırsa listeye dönülür.
  GoRoute(
    path: Routes.editInstrument,
    metadata: const {
      RouteMeta.anyOf: {Permissions.instrumentUpdate},
    },
    redirect: (context, state) =>
        state.extra is Instrument ? null : Routes.marketManagement,
    builder: (context, state) =>
        InstrumentFormScreen(instrument: state.extra! as Instrument),
  ),
  GoRoute(
    path: Routes.newAnnouncement,
    metadata: const {
      RouteMeta.anyOf: {Permissions.announcementCreate},
    },
    builder: (context, state) => const AnnouncementFormScreen(),
  ),
  GoRoute(
    path: Routes.editAnnouncement,
    metadata: const {
      RouteMeta.anyOf: {Permissions.announcementUpdate},
    },
    redirect: (context, state) =>
        state.extra is Announcement ? null : Routes.marketManagement,
    builder: (context, state) =>
        AnnouncementFormScreen(announcement: state.extra! as Announcement),
  ),
  GoRoute(
    path: Routes.reports,
    metadata: const {
      RouteMeta.anyOf: {Permissions.reportRead},
    },
    builder: (context, state) => const ReportsScreen(),
  ),
  // Yetki kodu olmayan sayfalar: giriş yapmış herkes açar.
  GoRoute(
    path: Routes.notifications,
    builder: (context, state) => const NotificationsScreen(),
  ),
  GoRoute(
    path: Routes.announcements,
    builder: (context, state) => const AnnouncementsScreen(),
  ),
  GoRoute(
    path: Routes.announcement,
    redirect: (context, state) =>
        state.extra is Announcement ? null : Routes.announcements,
    builder: (context, state) =>
        AnnouncementScreen(announcement: state.extra! as Announcement),
  ),
  GoRoute(
    path: Routes.profile,
    builder: (context, state) => const ProfileScreen(),
  ),
  GoRoute(
    path: Routes.changePassword,
    builder: (context, state) => const ChangePasswordScreen(),
  ),
  GoRoute(
    path: Routes.settings,
    builder: (context, state) => const SettingsScreen(),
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
            path: Routes.markets,
            builder: (context, state) => const MarketsScreen(),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: Routes.portfolio,
            metadata: const {
              RouteMeta.anyOf: {Permissions.portfolioRead},
            },
            builder: (context, state) => const PortfolioScreen(),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: Routes.leagues,
            metadata: const {
              RouteMeta.anyOf: {Permissions.leagueRead},
            },
            builder: (context, state) => const LeaguesScreen(),
            routes: [
              // İç içe route: detay aynı sekmenin içinde, listenin üstüne
              // açılır. Geri tuşu önce listeye döner.
              GoRoute(
                path: Routes.leagueSubPattern,
                metadata: const {
                  RouteMeta.anyOf: {Permissions.leagueRead},
                },
                builder: (context, state) => LeagueDetailScreen(
                  id: int.tryParse(state.pathParameters['id']!) ?? 0,
                ),
              ),
            ],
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
