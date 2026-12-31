// P07 – Uçtan uca katılma, silme ve lig portföyü testi
import 'package:borsalig_mobile/providers/portfolio_providers.dart';
import 'package:borsalig_mobile/screens/leagues/league_detail_screen.dart';
import 'package:borsalig_mobile/screens/leagues/leagues_screen.dart';
import 'package:borsalig_mobile/screens/portfolio/portfolio_screen.dart';
import 'package:borsalig_mobile/widgets/portfolio_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth_repository.dart';
import 'support/fake_backend.dart';
import 'support/pump_session.dart';
import 'support/test_league_data.dart';
import 'support/test_portfolio_data.dart';

void main() {
  late FakeBackend backend;

  setUp(() => backend = FakeBackend());

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder tab(String label) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );

  Finder picked(String portfolio) => find.descendant(
    of: find.byType(PortfolioPicker),
    matching: find.text(portfolio),
  );

  testWidgets('FR-LGE-03 kodla katılan kullanıcı "Portföyüm" ile lig '
      'portföyünü açar', (tester) async {
    backend.leagues.leagues = [league(campusId, role: null)];
    // Sahte backend: üyelik lig portföyünü de açar.
    backend.leagues.onWritten = () =>
        backend.portfolios.portfolios = [personal, campusLeague];
    final container = await pumpSession(
      tester,
      FakeAuthRepository(),
      savedToken: 'token-1',
      overrides: backend.overrides,
    );
    // Portföy sekmesi daha önce açılmış, listesi bellekte.
    await tap(tester, tab('Portföy'));
    expect(picked('Kişisel portföy'), findsOneWidget);

    await tap(tester, tab('Ligler'));
    expect(find.text('Henüz bir lige üye değilsin'), findsOneWidget);
    await tap(tester, find.text('Koduyla katıl').last);
    await tester.enterText(find.byType(TextField), 'kmp7x4qa');
    await tap(tester, find.text('Lige katıl'));
    expect(find.byType(LeagueDetailScreen), findsOneWidget);

    await tap(tester, find.text('Portföyüm'));
    expect(find.byType(PortfolioScreen), findsOneWidget);
    expect(picked('Kampüs Ligi'), findsOneWidget);
    expect(container.read(selectedPortfolioProvider)?.id, campusLeague.id);

    // Ligler sekmesi lig detayında bırakılmıştı, listede yeni lig vardır.
    await tap(tester, tab('Ligler'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(LeaguesScreen), findsOneWidget);
    expect(find.text('Kampüs Ligi'), findsOneWidget);
  });

  testWidgets('FR-LGE-21 silinen ligin portföyü seçiliyse kişisel portföye '
      'dönülür', (tester) async {
    backend.leagues.leagues = [league(campusId, role: 'OWNER')];
    backend.portfolios.portfolios = [personal, campusLeague];
    backend.leagues.onWritten = () =>
        backend.portfolios.remove(campusLeague.id);
    await pumpSession(
      tester,
      FakeAuthRepository(),
      savedToken: 'token-1',
      overrides: backend.overrides,
    );
    await tap(tester, tab('Ligler'));
    await tap(tester, find.text('Kampüs Ligi'));
    await tap(tester, find.text('Portföyüm'));
    expect(picked('Kampüs Ligi'), findsOneWidget);

    await tap(tester, tab('Ligler'));
    await tap(tester, find.text('Ligi sil'));
    await tap(tester, find.widgetWithText(FilledButton, 'Ligi sil'));
    expect(find.byType(LeaguesScreen), findsOneWidget);
    final requests = backend.portfolios.detailRequests.length;

    await tap(tester, tab('Portföy'));
    expect(picked('Kişisel portföy'), findsOneWidget);
    expect(find.text('100.976,02 ₺'), findsOneWidget);
    // Silinen portföy bir daha istenmez, hata mesajı çıkmaz.
    expect(
      backend.portfolios.detailRequests.skip(requests),
      isNot(contains(campusLeague.id)),
    );
    expect(find.text('Portföy bulunamadı'), findsNothing);
  });
}
