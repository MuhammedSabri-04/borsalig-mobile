// P08 – Üst bant kısayolu testleri
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/screens/alerts/alerts_screen.dart';
import 'package:borsalig_mobile/screens/markets/markets_screen.dart';
import 'package:borsalig_mobile/screens/watchlist/watchlists_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_backend.dart';
import '../support/fake_settings_storage.dart';
import '../support/pump_app.dart';
import '../support/pump_session.dart';
import '../support/test_users.dart';

const _watchlists = 'Takip ettiklerim';
const _alerts = 'Fiyat alarmları';

void main() {
  Future<GoRouter> open(
    WidgetTester tester, {
    User user = investor,
    bool developerMode = false,
    Size size = normalPhone,
  }) async {
    final container = await pumpSession(
      tester,
      FakeAuthRepository(user: user),
      savedToken: 'token-1',
      settings: FakeSettingsStorage(developerMode: developerMode),
      size: size,
      overrides: FakeBackend().overrides,
    );
    return container.read(routerProvider);
  }

  testWidgets('FR-WCH-08 takip kısayolu sadece Yatırımcının Piyasalar '
      'ekranındadır', (tester) async {
    for (final user in [viewer, marketManager, admin, investor]) {
      final router = await open(tester, user: user);
      router.go(Routes.markets);
      await tester.pumpAndSettle();
      expect(
        find.byTooltip(_watchlists),
        user == investor ? findsOneWidget : findsNothing,
        reason: user.roleCode,
      );
    }
    await tester.tap(find.byTooltip(_watchlists));
    await tester.pumpAndSettle();
    expect(find.byType(WatchlistsScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    expect(find.byType(MarketsScreen), findsOneWidget);
  });

  testWidgets('FR-ALR-09 alarm kısayolu Yatırımcının dört ekranındadır', (
    tester,
  ) async {
    for (final size in [normalPhone, landscapePhone]) {
      final router = await open(tester, size: size);
      for (final path in [
        Routes.dashboard,
        Routes.markets,
        Routes.portfolio,
        Routes.watchlists,
      ]) {
        router.go(path);
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(_alerts));
        await tester.pumpAndSettle();
        expect(find.byType(AlertsScreen), findsOneWidget, reason: path);
        router.pop();
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('FR-ALR-09 alarm kısayolu diğer rollerde yoktur', (tester) async {
    for (final user in [viewer, marketManager, admin]) {
      final router = await open(tester, user: user);
      for (final path in [Routes.dashboard, Routes.markets]) {
        router.go(path);
        await tester.pumpAndSettle();
        expect(
          find.byTooltip(_alerts),
          findsNothing,
          reason: '${user.roleCode} $path',
        );
      }
    }
  });

  testWidgets('FR-MOB-13 geliştirici modunda kısayollar işaretlidir, işaret '
      'yanındaki simgeye taşmaz', (tester) async {
    final router = await open(tester, user: viewer, developerMode: true);
    router.go(Routes.markets);
    await tester.pumpAndSettle();
    final tags = find.descendant(
      of: find.byType(FittedBox),
      matching: find.text('geliştirici'),
    );
    for (final tooltip in [_watchlists, _alerts]) {
      final icon = tester.getRect(find.byTooltip(tooltip));
      final inside = [
        for (var i = 0; i < tags.evaluate().length; i++)
          if (icon.contains(tester.getRect(tags.at(i)).center))
            tester.getRect(tags.at(i)),
      ];
      expect(inside, hasLength(1), reason: tooltip);
      expect(inside.single.left, greaterThanOrEqualTo(icon.left));
      expect(inside.single.right, lessThanOrEqualTo(icon.right));
    }
  });
}
