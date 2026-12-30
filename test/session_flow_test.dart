// P04 – Uçtan uca oturum testi
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/screens/auth/login_screen.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/screens/menu/menu_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth_repository.dart';
import 'support/pump_session.dart';
import 'support/test_users.dart';

void main() {
  /// Ekran durulana kadar her kareyi denetler.
  Future<void> settleWithout(WidgetTester tester, String text) async {
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(
        find.textContaining(text, skipOffstage: false),
        findsNothing,
        reason: '$i. kare',
      );
    }
  }

  Future<void> submitLogin(WidgetTester tester, String email) async {
    await tester.enterText(find.byType(TextFormField).first, email);
    await tester.enterText(find.byType(TextFormField).last, 'ornek-sifre');
    await tester.tap(find.widgetWithText(FilledButton, 'Giriş yap'));
  }

  testWidgets('FR-MOB-07 ikinci kullanıcı öncekinin hiçbir verisini görmez', (
    tester,
  ) async {
    final repository = FakeAuthRepository(token: 'token-a');
    await pumpSession(tester, repository);
    await submitLogin(tester, investor.email);
    await tester.pumpAndSettle();
    expect(find.text('Merhaba, ${investor.displayName}'), findsOneWidget);

    // A Menü'yü de açar, çıkışı Ana sayfa'dan yapar.
    await tester.tap(find.text('Menü'));
    await tester.pumpAndSettle();
    expect(find.textContaining(investor.displayName), findsOneWidget);
    await tester.tap(find.text('Ana sayfa').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Çıkış yap'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text(investor.email), findsNothing, reason: 'form boş açılır');

    repository
      ..user = viewer
      ..token = 'token-b';
    await submitLogin(tester, viewer.email);
    await settleWithout(tester, investor.displayName);
    expect(find.text('Merhaba, ${viewer.displayName}'), findsOneWidget);

    await tester.tap(find.text('Menü'));
    await settleWithout(tester, investor.displayName);
    expect(find.text('Can Kaya · İzleyici'), findsOneWidget);
  });

  testWidgets('FR-MOB-07 Menü açıkken oturum biterse yeni giriş Ana sayfa\'dan '
      'başlar', (tester) async {
    final repository = FakeAuthRepository();
    final container = await pumpSession(
      tester,
      repository,
      savedToken: 'token-1',
    );
    await tester.tap(find.text('Menü'));
    await tester.pumpAndSettle();
    expect(find.byType(MenuScreen), findsOneWidget);

    await container.read(authProvider.notifier).discardSession();
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    repository.user = viewer;
    await submitLogin(tester, viewer.email);
    await settleWithout(tester, investor.displayName);
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.byType(MenuScreen), findsNothing);
  });
}
