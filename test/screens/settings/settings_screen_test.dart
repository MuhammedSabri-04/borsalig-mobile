// P10 – Ayarlar ekranı testleri, P11 – yönetim kısayolu, P13 – "Yeni duyuru"
import 'dart:async';

import 'package:borsalig_mobile/core/config/app_config.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/providers/settings_providers.dart';
import 'package:borsalig_mobile/screens/alerts/alerts_screen.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/screens/menu/menu_items.dart';
import 'package:borsalig_mobile/screens/settings/settings_screen.dart';
import 'package:borsalig_mobile/widgets/info_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/fake_settings_storage.dart';
import '../../support/pump_session.dart';
import '../../support/test_users.dart';

void main() {
  late FakeSettingsStorage storage;
  late FakeBackend backend;
  late ProviderContainer container;

  setUp(() {
    storage = FakeSettingsStorage();
    backend = FakeBackend();
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Uygulamanın kendi yolundan: Menü → Ayarlar.
  Future<void> open(WidgetTester tester) async {
    container = await pumpSession(
      tester,
      FakeAuthRepository(user: viewer),
      savedToken: 'token-1',
      settings: storage,
      overrides: backend.overrides,
    );
    await tap(tester, find.text('Menü'));
    await tap(tester, find.text('Ayarlar'));
    expect(find.byType(SettingsScreen), findsOneWidget);
  }

  Brightness brightness(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(SettingsScreen))).brightness;

  /// Seçili seçeneklerin metni, yukarıdan aşağı.
  List<Object?> selected(WidgetTester tester) => [
    for (final button in tester.widgetList<SegmentedButton<Object?>>(
      find.byWidgetPredicate((widget) => widget is SegmentedButton),
    ))
      (button.segments
                  .firstWhere((s) => button.selected.contains(s.value))
                  .label!
              as Text)
          .data,
  ];

  testWidgets('FR-MOB-12 kayıtlı ayar yokken "Sistem" ve 5 saniye seçilidir', (
    tester,
  ) async {
    await open(tester);
    expect(selected(tester), ['Sistem', '5 saniye']);
    for (final text in ['Açık', 'Koyu', '3 saniye']) {
      expect(find.text(text), findsOneWidget);
    }
  });

  testWidgets('FR-MOB-12 tema hemen uygulanır, saklanır ve yeniden açılınca '
      'durur', (tester) async {
    await open(tester);
    expect(brightness(tester), Brightness.light);
    await tap(tester, find.text('Koyu'));
    expect(brightness(tester), Brightness.dark);
    expect(storage.themeMode, 'dark');
    await tap(tester, find.text('Açık'));
    expect(brightness(tester), Brightness.light);
    await tap(tester, find.text('Koyu'));

    await open(tester);
    expect(brightness(tester), Brightness.dark);
    expect(selected(tester).first, 'Koyu');
  });

  testWidgets('FR-MOB-12 fiyat aralığı seçilir, saklanır ve uygulanır', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text('3 saniye'));
    expect(storage.refreshSeconds, 3);
    expect(container.read(refreshSecondsProvider), 3);

    container.read(routerProvider).go(Routes.markets);
    await tester.pumpAndSettle();
    final before = backend.instruments.listRequests.length;
    for (var i = 0; i < 2; i++) {
      await tester.pump(const Duration(seconds: 3));
      await tester.pump();
    }
    expect(backend.instruments.listRequests, hasLength(before + 2));
  });

  testWidgets('FR-MOB-13 geliştirici modu gizli butonları ve sayfaları açar, '
      'kapanınca geri alır', (tester) async {
    await open(tester);
    expect(find.text('Geliştirici modu'), findsOneWidget);
    expect(
      find.text('Gizli butonları göster. Sadece test sürümünde görünür.'),
      findsOneWidget,
    );
    final router = container.read(routerProvider);
    await tap(tester, find.byType(Switch));
    expect(storage.developerMode, isTrue);
    unawaited(router.push(Routes.alerts));
    await tester.pumpAndSettle();
    expect(find.byType(AlertsScreen), findsOneWidget);

    router.go(Routes.dashboard);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Fiyat alarmları'), findsOneWidget);
    // Üst banttaki alarm simgesi, "Yeni duyuru" ve yönetim kısayolları
    // işaretlidir.
    final shortcuts = menuItems.where(
      (item) => item.section == MenuSection.management,
    );
    expect(find.text('geliştirici'), findsNWidgets(2 + shortcuts.length));

    unawaited(router.push(Routes.settings));
    await tester.pumpAndSettle();
    await tap(tester, find.byType(Switch));
    expect(storage.developerMode, isFalse);
    await tap(tester, find.byTooltip('Geri'));
    expect(find.byTooltip('Fiyat alarmları'), findsNothing);
    router.go(Routes.alerts);
    await tester.pumpAndSettle();
    expect(find.byType(AlertsScreen), findsNothing);
    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('FR-MOB-12 sürüm ve sunucunun adı yazar', (tester) async {
    await open(tester);
    final rows = tester.widgetList<InfoRow>(find.byType(InfoRow));
    expect(
      [for (final row in rows) (row.label, row.value)],
      [
        ('Sürüm', AppConfig.version),
        ('Sunucu', AppConfig.serverLabel(AppConfig.apiBaseUrl)),
      ],
    );
  });
}
