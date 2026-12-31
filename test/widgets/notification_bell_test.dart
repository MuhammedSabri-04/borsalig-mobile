// P09 – Bildirim zili testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/screens/auth/login_screen.dart';
import 'package:borsalig_mobile/screens/auth/register_screen.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/widgets/notification_bell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_backend.dart';
import '../support/fake_notification_repository.dart';
import '../support/pump_app.dart';
import '../support/pump_session.dart';
import '../support/test_league_data.dart';
import '../support/test_users.dart';

void main() {
  late FakeNotificationRepository repository;

  setUp(() => repository = FakeNotificationRepository()..unreadCount = 3);

  Future<ProviderContainer> open(
    WidgetTester tester, {
    FakeAuthRepository? auth,
    String? savedToken = 'token-1',
    Size size = normalPhone,
    double textScale = 1,
    bool animations = false,
  }) => pumpSession(
    tester,
    auth ?? FakeAuthRepository(),
    savedToken: savedToken,
    notifications: repository,
    size: size,
    textScale: textScale,
    animations: animations,
    overrides: FakeBackend().overrides,
  );

  final bell = find.byType(NotificationBell);

  /// Zilin üstünde çizilen rozetin yazısı. Rozet yoksa null.
  String? badgeOf(WidgetTester tester) => tester
      .widgetList<Text>(find.descendant(of: bell, matching: find.byType(Text)))
      .singleOrNull
      ?.data;

  testWidgets('FR-NTF-04 sayı 0 ise rozet yoktur, 99 aşılınca "99+" yazar', (
    tester,
  ) async {
    for (final (count, badge, tooltip) in [
      (0, null, 'Bildirimler'),
      (3, '3', 'Bildirimler, 3 okunmamış'),
      (99, '99', 'Bildirimler, 99 okunmamış'),
      (100, '99+', 'Bildirimler, 100 okunmamış'),
    ]) {
      repository.unreadCount = count;
      await open(tester);
      expect(badgeOf(tester), badge);
      expect(find.byTooltip(tooltip), findsOneWidget);
    }
  });

  testWidgets('FR-NTF-04 rozet kehribardır, zilin alanından taşmaz', (
    tester,
  ) async {
    for (final (count, scale) in [
      (3, 1.0),
      (42, 1.3),
      (100, 1.0),
      (100, 1.3),
      (100, 2.0),
    ]) {
      repository.unreadCount = count;
      await open(tester, size: smallPhone, textScale: scale);
      final label = find.descendant(of: bell, matching: find.byType(Text));
      final badge = find
          .ancestor(of: label, matching: find.byType(Container))
          .first;
      final decoration =
          tester.widget<Container>(badge).decoration! as ShapeDecoration;
      final colors = AppColors.of(tester.element(bell));
      expect(decoration.color, colors.accent);
      final reason = '$count x$scale';
      final area = tester.getRect(bell);
      final rect = tester.getRect(badge);
      expect(rect.left, greaterThanOrEqualTo(area.left), reason: reason);
      expect(rect.right, lessThanOrEqualTo(area.right), reason: reason);
      expect(rect.top, greaterThanOrEqualTo(area.top), reason: reason);
      expect(rect.height, greaterThanOrEqualTo(18), reason: reason);
      expect(rect.width, greaterThanOrEqualTo(rect.height), reason: reason);
      // Yazı rozetin içine sığar.
      final text = tester.getRect(label);
      expect(rect.contains(text.topLeft), isTrue, reason: reason);
      expect(text.right, lessThanOrEqualTo(rect.right), reason: reason);
      expect(text.bottom, lessThanOrEqualTo(rect.bottom), reason: reason);
    }
  });

  testWidgets('FR-NTF-04 zil girişli ekranlarda en sağdadır, dikeyde ve '
      'yatayda', (tester) async {
    for (final size in [normalPhone, landscapePhone]) {
      final container = await open(tester, size: size);
      for (final path in [
        Routes.dashboard,
        Routes.markets,
        Routes.portfolio,
        Routes.leagues,
        Routes.menu,
        Routes.league(campusId),
        Routes.instrument(1),
        Routes.orders,
        Routes.watchlists,
        Routes.alerts,
      ]) {
        container.read(routerProvider).go(path);
        await tester.pumpAndSettle();
        expect(bell, findsOneWidget, reason: '$path $size');
        expect(badgeOf(tester), '3', reason: '$path $size');
        final others = find.descendant(
          of: find.ancestor(of: bell, matching: find.byType(Row)).first,
          matching: find.byType(IconButton),
        );
        for (final button in others.evaluate()) {
          expect(
            tester.getRect(find.byWidget(button.widget)).right,
            lessThanOrEqualTo(tester.getRect(bell).right),
            reason: '$path $size',
          );
        }
      }
    }
  });

  testWidgets('FR-MOB-11 form sayfasında zil yoktur, istek atılmaz; dönünce '
      'bir istek', (tester) async {
    final container = await open(tester);
    final router = container.read(routerProvider);
    for (final path in [
      Routes.order(1, OrderSide.buy),
      Routes.joinLeague,
      Routes.newLeague,
      Routes.editLeague(campusId),
      Routes.addToWatchlist(1),
      Routes.newAlert(1),
    ]) {
      unawaited(router.push(path));
      await tester.pumpAndSettle();
      expect(bell, findsNothing, reason: path);
      final before = repository.countRequests;
      await tester.pump(const Duration(minutes: 5));
      expect(repository.countRequests, before, reason: path);

      router.pop();
      await tester.pumpAndSettle();
      expect(bell, findsOneWidget, reason: path);
      expect(repository.countRequests, before + 1, reason: path);
    }
  });

  testWidgets('FR-MOB-11 üst üste iki zilli ekranda 30 saniyede tek istek '
      'gider', (tester) async {
    final container = await open(tester);
    unawaited(container.read(routerProvider).push(Routes.alerts));
    await tester.pumpAndSettle();
    expect(
      find.byType(NotificationBell, skipOffstage: false),
      findsNWidgets(2),
    );
    final before = repository.countRequests;
    await tester.pump(const Duration(seconds: 30));
    expect(repository.countRequests, before + 1);
    await tester.pump(const Duration(seconds: 30));
    expect(repository.countRequests, before + 2);
  });

  testWidgets('FR-MOB-11 uygulama arkadayken istek atılmaz, öne gelince rozet '
      'yenilenir', (tester) async {
    await open(tester);
    final before = repository.countRequests;
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump(const Duration(minutes: 5));
    expect(repository.countRequests, before);

    repository.unreadCount = 7;
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(repository.countRequests, before + 1);
    expect(badgeOf(tester), '7');
  });

  testWidgets('FR-MOB-11 girişsiz ekranlarda sayı istenmez', (tester) async {
    await open(tester, savedToken: null);
    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.tap(find.text('Kayıt ol'));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsOneWidget);
    await tester.pump(const Duration(minutes: 5));
    expect(bell, findsNothing);
    expect(repository.countRequests, 0);
  });

  testWidgets('FR-MOB-11 sayı okunamayınca rozet yoktur ve mesaj çıkmaz', (
    tester,
  ) async {
    repository.countError = const ApiException(message: 'Sunucuya ulaşılamadı');
    await open(tester);
    expect(badgeOf(tester), isNull);
    expect(find.byTooltip('Bildirimler'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    repository.countError = null;
    await tester.pump(const Duration(seconds: 30));
    await tester.pump();
    expect(badgeOf(tester), '3');

    // Sonraki hata son sayıyı silmez.
    repository.countError = const ApiException(message: 'Sunucuya ulaşılamadı');
    await tester.pump(const Duration(seconds: 30));
    await tester.pump();
    expect(badgeOf(tester), '3');
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('FR-MOB-07 kullanıcı değişince eski rozet hiçbir karede '
      'görünmez', (tester) async {
    final auth = FakeAuthRepository();
    final container = await open(tester, auth: auth, animations: true);
    await tester.pump(const Duration(seconds: 1));
    expect(badgeOf(tester), '3');

    await container.read(authProvider.notifier).logout();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(LoginScreen), findsOneWidget);

    // İkinci kullanıcının sayısı gecikir, o arada ilkininki çizilmemeli.
    auth
      ..user = viewer
      ..token = 'token-2';
    repository.unreadCount = 8;
    final gate = repository.gate = Completer<void>();
    await tester.enterText(find.byType(TextFormField).first, 'can@example.com');
    await tester.enterText(find.byType(TextFormField).last, 'ornek-sifre');
    await tester.tap(find.widgetWithText(FilledButton, 'Giriş yap'));
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 25));
      expect(badgeOf(tester), isNull, reason: 'kare $i');
    }
    expect(find.byType(DashboardScreen), findsOneWidget);
    gate.complete();
    await tester.pump();
    await tester.pump();
    expect(badgeOf(tester), '8');
  });
}
