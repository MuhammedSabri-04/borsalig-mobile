// P04 – Yönlendirme kuralı testleri
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/router/route_guard.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/test_users.dart';

void main() {
  Redirect? go(
    AuthState auth,
    String location, {
    Set<String> anyOf = const {},
    bool developerMode = false,
  }) => redirectFor(
    auth: auth,
    location: location,
    anyOf: anyOf,
    developerMode: developerMode,
  );
  Redirect to(String path) => (path: path, message: null);
  const forbidden = (path: Routes.dashboard, message: noAccessMessage);

  test('FR-MOB-08 1: oturum bilinmiyorken sadece açılış açılır', () {
    const auth = AuthChecking();
    expect(go(auth, Routes.splash), isNull);
    expect(go(auth, Routes.login), to(Routes.splash));
    expect(go(auth, Routes.dashboard), to(Routes.splash));
  });

  test('FR-MOB-08 2: girişsiz kullanıcı Login ve Register açabilir', () {
    const auth = SignedOut();
    expect(go(auth, Routes.login), isNull);
    expect(go(auth, Routes.register), isNull);
    expect(go(auth, Routes.splash), to(Routes.login));
    expect(go(auth, Routes.dashboard), to(Routes.login));
    expect(go(auth, Routes.menu), to(Routes.login));
  });

  test('FR-MOB-08 3: girişli kullanıcı giriş sayfalarını açamaz', () {
    const auth = SignedIn(viewer);
    for (final page in [Routes.splash, Routes.login, Routes.register]) {
      expect(go(auth, page), to(Routes.dashboard), reason: page);
    }
  });

  test('FR-MOB-08 4: kodu olmayan kullanıcı Ana sayfa\'ya döner', () {
    const auth = SignedIn(viewer);
    expect(go(auth, '/orders', anyOf: {Permissions.orderCreate}), forbidden);
    expect(
      go(
        auth,
        '/admin',
        anyOf: {Permissions.marketManage, Permissions.reportRead},
      ),
      forbidden,
    );
  });

  test('FR-MOB-08 5: diğer durumlarda sayfa açılır', () {
    const auth = SignedIn(investor);
    expect(go(auth, Routes.dashboard), isNull);
    expect(go(auth, Routes.menu), isNull);
    expect(
      go(
        auth,
        '/orders',
        anyOf: {Permissions.marketManage, Permissions.orderCreate},
      ),
      isNull,
      reason: 'kodlardan biri yeter',
    );
  });

  test('FR-MOB-13 geliştirici modu sadece yetki kuralını atlar', () {
    const anyOf = {Permissions.orderCreate};
    expect(
      go(const SignedIn(viewer), '/orders', anyOf: anyOf, developerMode: true),
      isNull,
    );
    expect(
      go(const SignedOut(), '/orders', anyOf: anyOf, developerMode: true),
      to(Routes.login),
    );
    expect(
      go(const AuthChecking(), '/orders', anyOf: anyOf, developerMode: true),
      to(Routes.splash),
    );
  });
}
