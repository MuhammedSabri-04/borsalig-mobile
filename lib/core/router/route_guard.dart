// P04 – Sayfa koruması
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:go_router/go_router.dart';

/// Sayfanın yetki koşulu route tanımına yazılır:
/// `metadata: const {RouteMeta.anyOf: {Permissions.orderCreate}}`
abstract final class RouteMeta {
  static const anyOf = 'anyOf';

  /// Yazılmamışsa boş küme: giriş yapmış herkes açabilir.
  static Set<String> anyOfOf(GoRouterState state) =>
      state.metadata[anyOf] as Set<String>? ?? const {};
}

/// Gidilecek yer ve varsa kullanıcıya gösterilecek neden.
typedef Redirect = ({String path, String? message});

const noAccessMessage = 'Bu sayfaya erişim yetkin yok';

/// Beş yönlendirme kuralı, sırayla (06 bölüm 6). Null: sayfa açılabilir.
///
/// Sadece arayüz içindir, asıl kontrolü her istekte backend yapar.
Redirect? redirectFor({
  required AuthState auth,
  required String location,
  required Set<String> anyOf,
  required bool developerMode,
}) {
  final isGuestPage = location == Routes.login || location == Routes.register;
  switch (auth) {
    case AuthChecking():
      return location == Routes.splash ? null : _to(Routes.splash);
    case SignedOut():
      return isGuestPage ? null : _to(Routes.login);
    case SignedIn(:final user):
      if (isGuestPage || location == Routes.splash) {
        return _to(Routes.dashboard);
      }
      if (!developerMode && !Permissions.matches(anyOf, user.permissions)) {
        return _to(Routes.dashboard, message: noAccessMessage);
      }
      return null;
  }
}

Redirect _to(String path, {String? message}) => (path: path, message: message);
