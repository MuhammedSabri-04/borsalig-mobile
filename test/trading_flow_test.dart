// P06 – Uçtan uca alım, satım ve kullanıcı değişimi testi
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/models/portfolio_summary.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/screens/portfolio/portfolio_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth_repository.dart';
import 'support/fake_backend.dart';
import 'support/pump_session.dart';
import 'support/test_portfolio_data.dart';
import 'support/test_users.dart';

void main() {
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder tab(String label) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );

  testWidgets('FR-TRD-02 alım portföye yansır, satım pozisyonu kaldırır', (
    tester,
  ) async {
    final backend = FakeBackend();
    final bought = portfolio(
      personal.id,
      cashBalance: 96809.63,
      reservedCash: 0,
      availableCash: 96809.63,
      holdingsValue: 3184,
      totalValue: 99993.63,
      profitLoss: -6.37,
      holdings: [holding(1, 'THYAO', quantity: 10)],
    );
    backend.portfolios.details[personal.id] = newPortfolio(personal.id);
    // Sahte backend: emir portföyü değiştirir, mobil hesaplamaz.
    backend.orders.onCreated = (request) =>
        backend.portfolios.details[personal.id] = request.side == OrderSide.buy
        ? bought
        : newPortfolio(personal.id);

    await pumpSession(
      tester,
      FakeAuthRepository(),
      savedToken: 'token-1',
      overrides: backend.overrides,
    );
    await tap(tester, tab('Portföy'));
    expect(find.text('Henüz pozisyonun yok'), findsOneWidget);

    await tap(tester, find.text('Piyasalara git'));
    await tester.scrollUntilVisible(
      find.text('THYAO'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tap(tester, find.text('THYAO'));
    await tap(tester, find.text('Al'));
    await tester.enterText(find.byType(TextField), '10');
    await tap(tester, find.text('Emri gönder'));
    expect(find.text('10 adet THYAO aldın.'), findsOneWidget);

    await tap(tester, find.text('Portföye git'));
    expect(find.byType(PortfolioScreen), findsOneWidget);
    expect(find.text('99.993,63 ₺'), findsOneWidget);
    expect(find.text('Zarar −6,37 ₺'), findsOneWidget);
    expect(find.text('THYAO  10 adet'), findsOneWidget);

    await tap(tester, find.byTooltip('THYAO seçenekleri'));
    await tap(tester, find.text('Sat'));
    await tap(tester, find.text('Tümünü sat'));
    await tap(tester, find.text('Emri gönder'));
    expect(find.text('10 adet THYAO sattın.'), findsOneWidget);
    await tap(tester, find.text('Portföye git'));
    expect(find.text('Henüz pozisyonun yok'), findsOneWidget);

    await tap(tester, tab('Menü'));
    await tap(tester, find.text('Emirlerim'));
    expect(find.text('THYAO  Satım, 10 adet'), findsOneWidget);
    expect(find.text('THYAO  Alım, 10 adet'), findsOneWidget);
  });

  testWidgets('FR-MOB-07 ikinci kullanıcı öncekinin portföyünü görmez', (
    tester,
  ) async {
    final auth = FakeAuthRepository();
    final backend = FakeBackend();
    backend.portfolios.portfolios = [personal, campusLeague];
    await pumpSession(
      tester,
      auth,
      savedToken: 'token-1',
      overrides: backend.overrides,
    );
    await tap(tester, tab('Portföy'));
    await tap(tester, find.text('Kişisel portföy'));
    await tap(tester, find.widgetWithText(MenuItemButton, 'Kampüs Ligi'));
    expect(find.text('100.976,02 ₺'), findsOneWidget);

    await tap(tester, tab('Menü'));
    await tap(tester, find.text('Profil'));
    await tap(tester, find.text('Çıkış yap'));
    await tap(tester, find.widgetWithText(FilledButton, 'Çıkış yap'));

    // İkinci kullanıcının da kişisel portföyü vardır, id'si başkadır.
    auth
      ..user = User(
        id: 99,
        email: 'deniz@example.com',
        displayName: 'Deniz Ak',
        roleCode: investor.roleCode,
        permissions: investor.permissions,
      )
      ..token = 'token-2';
    backend.portfolios
      ..portfolios = [const PortfolioSummary(id: 70, totalValue: 100000)]
      ..details = {70: newPortfolio(70)}
      ..detailRequests.clear();
    await tester.enterText(
      find.byType(TextFormField).first,
      'deniz@example.com',
    );
    await tester.enterText(find.byType(TextFormField).last, 'ornek-sifre');
    await tap(tester, find.widgetWithText(FilledButton, 'Giriş yap'));

    await tester.tap(tab('Portföy'));
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      for (final old in ['100.976,02 ₺', 'Kampüs Ligi']) {
        expect(
          find.text(old, skipOffstage: false),
          findsNothing,
          reason: '$i. kare',
        );
      }
    }
    expect(find.text('Kişisel portföy'), findsOneWidget);
    expect(find.text('Kâr/zarar 0,00 ₺'), findsOneWidget);
    expect(backend.portfolios.detailRequests, everyElement(70));
  });
}
