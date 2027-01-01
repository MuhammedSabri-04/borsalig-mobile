// P10 – Giriş geçişi testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/providers/welcome_provider.dart';
import 'package:borsalig_mobile/screens/auth/login_screen.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/screens/dashboard/portfolio_section.dart';
import 'package:borsalig_mobile/screens/menu/menu_screen.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/rank_row.dart';
import 'package:borsalig_mobile/widgets/welcome_transition.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_backend.dart';
import '../support/pump_app.dart';
import '../support/pump_session.dart';
import '../support/test_league_data.dart';
import '../support/test_users.dart';

const _screen = Rect.fromLTWH(0, 0, 390, 844);

void main() {
  late FakeBackend backend;
  late FakeAuthRepository auth;
  late ProviderContainer container;

  setUp(() {
    backend = FakeBackend();
    backend.leagues
      ..leagues = [league(1, name: 'Kampüs Ligi', status: 'ACTIVE')]
      ..ranking = ranking;
    auth = FakeAuthRepository();
  });

  Future<void> wait(WidgetTester tester, int milliseconds) =>
      tester.pump(Duration(milliseconds: milliseconds));

  Future<void> open(
    WidgetTester tester, {
    String? savedToken,
    Size size = normalPhone,
    double textScale = 1,
    bool animations = true,
  }) async {
    container = await pumpSession(
      tester,
      auth,
      savedToken: savedToken,
      size: size,
      textScale: textScale,
      animations: animations,
      overrides: backend.overrides,
    );
    // Login'in açılış çubukları yerine oturur.
    for (var i = 0; i < 5; i++) {
      await wait(tester, 600);
    }
  }

  /// Giriş yapar. Örtü ilk karesindedir, ana sayfa açılmıştır.
  Future<void> login(WidgetTester tester) async {
    await tester.enterText(find.byType(TextFormField).first, auth.user.email);
    await tester.enterText(find.byType(TextFormField).last, 'ornek-sifre');
    final button = find.widgetWithText(FilledButton, 'Giriş yap');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
  }

  final cover = find.byKey(WelcomeTransition.coverKey);

  void expectRect(Rect actual, Rect expected) {
    for (final (a, b) in [
      (actual.left, expected.left),
      (actual.top, expected.top),
      (actual.right, expected.right),
      (actual.bottom, expected.bottom),
    ]) {
      expect(a, moreOrLessEquals(b, epsilon: 0.5), reason: '$actual');
    }
  }

  /// Örtü, [login]'den sonra inişini bitirmek üzereyken nerede?
  Future<Rect> landing(WidgetTester tester) async {
    // Gerçekte olduğu gibi arada kareler çizilir, bölümler bu sırada gelir.
    for (var i = 0; i < 229; i++) {
      await wait(tester, 10);
    }
    return tester.getRect(cover);
  }

  testWidgets('FR-MOB-16 çubuk ekranı kaplar, adı yazar ve sıra satırına '
      'iner', (tester) async {
    await open(tester);
    final anchors = container.read(welcomeAnchorsProvider);
    final bar = tester.getRect(find.byKey(anchors.loginBar));
    expect(bar.height, 46);
    await login(tester);
    // Kullanıcının çubuğunun o anki yerinden başlar.
    expectRect(tester.getRect(cover), bar);

    await wait(tester, 250);
    final growing = tester.getRect(cover);
    expect(growing.height, inExclusiveRange(bar.height, _screen.height));
    await wait(tester, 250);
    expectRect(tester.getRect(cover), _screen);
    expect(find.text('Hoş geldin, Elif Demir'), findsOneWidget);

    await wait(tester, 1190);
    expectRect(tester.getRect(cover), _screen);
    await wait(tester, 600);
    expectRect(tester.getRect(cover), tester.getRect(find.byType(RankRow)));
    await wait(tester, 20);
    await tester.pump();
    expect(cover, findsNothing);
    expect(container.read(welcomeProvider), isNull);
    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('FR-MOB-16 ana sayfanın istekleri örtü kalkmadan gider', (
    tester,
  ) async {
    await open(tester);
    await login(tester);
    await wait(tester, 50);
    expect(cover, findsOneWidget);
    expect(backend.leagues.listRequests, hasLength(1));
    expect(backend.leagues.rankingRequests, hasLength(1));
    expect(backend.portfolios.listRequests, 1);
    expect(backend.announcements.listRequests, hasLength(1));
    await wait(tester, 2400);
  });

  testWidgets('FR-MOB-16 örtü varken ekran dokunmaya kapalıdır', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    await login(tester);
    await wait(tester, 600);
    expect(find.semantics.byLabel('Hoş geldin, Elif Demir'), findsOne);
    expect(find.semantics.byLabel('Kampüs Ligi'), findsNothing);
    await tester.tap(find.text('Menü'), warnIfMissed: false);
    await wait(tester, 1710);
    await tester.pump();
    expect(cover, findsNothing);
    expect(find.byType(MenuScreen), findsNothing);
    await tester.tap(find.text('Menü'));
    await wait(tester, 50);
    expect(find.byType(MenuScreen), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('FR-MOB-16 örtü inerken açılan yerler de dokunmaya kapalıdır', (
    tester,
  ) async {
    await open(tester);
    await login(tester);
    await wait(tester, 1710);
    await wait(tester, 450);
    final menu = find.text('Menü');
    expect(tester.getRect(cover).overlaps(tester.getRect(menu)), isFalse);
    await tester.tap(menu, warnIfMissed: false);
    await wait(tester, 200);
    await tester.pump();
    expect(cover, findsNothing);
    expect(find.byType(MenuScreen), findsNothing);
  });

  testWidgets('FR-MOB-16 kayıtta ekranın üst kenarından başlar', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Kayıt ol'));
    await wait(tester, 600);
    await tester.enterText(find.byType(TextFormField).at(0), 'Elif Demir');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'elif@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'ornek-sifre');
    await tester.tap(find.widgetWithText(FilledButton, 'Kayıt ol'));
    await tester.pump();
    expectRect(tester.getRect(cover), const Rect.fromLTWH(0, 0, 390, 0));
    expectRect(await landing(tester), tester.getRect(find.byType(RankRow)));
    await wait(tester, 50);
  });

  testWidgets('FR-MOB-16 yatay telefonda küçük bantta çubuk yokken de '
      'oynar', (tester) async {
    await open(tester, size: landscapePhone);
    await login(tester);
    expectRect(tester.getRect(cover), const Rect.fromLTWH(0, 0, 844, 0));
    await wait(tester, 2400);
    await tester.pump();
    expect(cover, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('FR-MOB-16 devam eden ligi olmayanda portföy bölümüne iner', (
    tester,
  ) async {
    backend.leagues.leagues = [];
    await open(tester);
    await login(tester);
    final rect = await landing(tester);
    expectRect(rect, tester.getRect(find.byType(PortfolioSection)));
    await wait(tester, 50);
  });

  for (final (name, user, isSlow) in [
    ('hedef bölümü olmayan İzleyici', viewer, false),
    ('bölümleri daha okunmamış Yatırımcı', investor, true),
  ]) {
    testWidgets('FR-MOB-16 $name için örtü üst banda iner ve kaybolur', (
      tester,
    ) async {
      auth.user = user;
      final gate = Completer<void>();
      if (isSlow) {
        backend.leagues.gate = gate;
        backend.portfolios.gate = gate;
      }
      await open(tester);
      await login(tester);
      expectRect(
        await landing(tester),
        const Rect.fromLTWH(0, 0, 390, AppTopBar.height),
      );
      await wait(tester, 50);
      await tester.pump();
      expect(cover, findsNothing);
      gate.complete();
      await tester.pump();
    });
  }

  testWidgets('FR-MOB-16 otomatik girişte oynamaz', (tester) async {
    await open(tester, savedToken: 'token-1');
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(container.read(welcomeProvider), isNull);

    container = await pumpSession(
      tester,
      auth,
      savedToken: 'token-1',
      animations: true,
      overrides: backend.overrides,
    );
    for (var i = 0; i < 20; i++) {
      expect(cover, findsNothing, reason: '$i. kare');
      await wait(tester, 50);
    }
  });

  testWidgets('FR-MOB-16 hatalı girişte oynamaz', (tester) async {
    await open(tester);
    auth.error = const ApiException(
      status: 401,
      code: '1008',
      message: 'E-posta veya şifre hatalı',
    );
    await login(tester);
    await wait(tester, 300);
    expect(cover, findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('FR-MOB-16 animasyon kapalıyken hiç çizilmez', (tester) async {
    await open(tester, animations: false);
    await login(tester);
    expect(cover, findsNothing);
    expect(container.read(welcomeProvider), isNull);
    await tester.pumpAndSettle();
    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('FR-MOB-16 geçiş sürerken oturum biterse örtü kalkar', (
    tester,
  ) async {
    await open(tester);
    await login(tester);
    await wait(tester, 700);
    expect(cover, findsOneWidget);
    await container.read(authProvider.notifier).discardSession();
    await tester.pump();
    expect(cover, findsNothing);
    await wait(tester, 600);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(container.read(welcomeProvider), isNull);

    // Yeni giriş geçişi baştan oynatır.
    await login(tester);
    expect(cover, findsOneWidget);
    await wait(tester, 2400);
    await tester.pump();
    expect(cover, findsNothing);
  });

  testWidgets('FR-MOB-16 en uzun ad küçük ekranda ve büyük yazıda sığar', (
    tester,
  ) async {
    final name = 'Abdurrahman Müşerref ' * 2 + 'Yıldırım';
    auth.user = User(
      id: investor.id,
      email: investor.email,
      displayName: name,
      roleCode: investor.roleCode,
      permissions: investor.permissions,
    );
    await open(tester, size: smallPhone, textScale: 1.3);
    await login(tester);
    await wait(tester, 600);
    final text = tester.getRect(find.text('Hoş geldin, $name'));
    expect(text.left, greaterThanOrEqualTo(28));
    expect(text.right, lessThanOrEqualTo(360 - 28));
    expect(tester.takeException(), isNull);
    await wait(tester, 1900);
  });
}
