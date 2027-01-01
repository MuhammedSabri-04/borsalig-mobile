// P13 – Piyasa yönetimi: sayfa, sekmeler ve yetkiler
import 'dart:async';

import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/screens/management/announcement_form_screen.dart';
import 'package:borsalig_mobile/screens/management/announcements_tab.dart';
import 'package:borsalig_mobile/screens/management/instrument_form_screen.dart';
import 'package:borsalig_mobile/screens/management/instruments_tab.dart';
import 'package:borsalig_mobile/screens/management/market_event_tab.dart';
import 'package:borsalig_mobile/screens/management/market_management_screen.dart';
import 'package:borsalig_mobile/widgets/app_tabs.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/empty_api.dart';
import '../../support/fake_announcement_repository.dart';
import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/fake_settings_storage.dart';
import '../../support/pump_session.dart';
import '../../support/test_market_data.dart';
import '../../support/test_users.dart';

const _noTabs = 'Piyasa ve sektör düzenleme web arayüzündedir';

User _withCodes(Set<String> codes) => User(
  id: marketManager.id,
  email: marketManager.email,
  displayName: marketManager.displayName,
  roleCode: 'DENEME',
  permissions: codes,
);

void main() {
  late FakeBackend backend;
  late FakeAuthRepository auth;
  late ProviderContainer container;

  setUp(() {
    backend = FakeBackend();
    backend.instruments.instruments = [thyao];
    backend.announcements.announcements = [announcement(1)];
    auth = FakeAuthRepository();
  });

  Future<void> open(
    WidgetTester tester, {
    User user = marketManager,
    bool developerMode = false,
  }) async {
    auth.user = user;
    container = await pumpSession(
      tester,
      auth,
      savedToken: 'token-1',
      settings: FakeSettingsStorage(developerMode: developerMode),
      overrides: backend.overrides,
    );
    backend.instruments.listRequests.clear();
    backend.announcements.listRequests.clear();
    unawaited(container.read(routerProvider).push(Routes.marketManagement));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    // Uzun adlı sekmeler yana kayar.
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Üst bandın sekmeleri, şerit yoksa boş.
  List<String> tabs(WidgetTester tester) => [
    for (final strip in tester.widgetList<AppTabs>(
      find.descendant(
        of: find.byType(AppTopBar),
        matching: find.byType(AppTabs),
      ),
    ))
      ...strip.labels,
  ];

  /// Ekrandaki sekme, butonlar ve satır menüsü.
  List<String> visible() => [
    for (final type in [InstrumentsTab, MarketEventTab, AnnouncementsTab])
      if (find.byType(type).evaluate().isNotEmpty) '$type',
    for (final label in ['Varlık ekle', 'Durdur', 'Uygula', 'Yeni duyuru'])
      if (find.text(label).evaluate().isNotEmpty) label,
    if (find.byTooltip('THYAO seçenekleri').evaluate().isNotEmpty) '⋮',
    for (final label in ['Düzenle', 'Sil'])
      if (find.text(label).evaluate().isNotEmpty) label,
  ];

  testWidgets('FR-MKT-13 FR-SIM-11 FR-ANN-05 her kod sadece kendi sekmesini '
      've butonunu açar, tek sekmede şerit yoktur', (tester) async {
    for (final (code, expected) in const [
      (Permissions.instrumentCreate, ['InstrumentsTab', 'Varlık ekle']),
      (Permissions.instrumentUpdate, ['InstrumentsTab', '⋮']),
      (Permissions.instrumentDelete, ['InstrumentsTab', '⋮']),
      (Permissions.marketEventTrigger, ['MarketEventTab', 'Durdur', 'Uygula']),
      (Permissions.announcementCreate, ['AnnouncementsTab', 'Yeni duyuru']),
      (Permissions.announcementUpdate, ['AnnouncementsTab', 'Düzenle']),
      (Permissions.announcementDelete, ['AnnouncementsTab', 'Sil']),
    ]) {
      await open(tester, user: _withCodes({code}));
      expect(visible(), expected, reason: code);
      expect(tabs(tester), isEmpty, reason: code);
    }
  });

  testWidgets('FR-SIM-11 MARKET_EVENT_TRIGGER yoksa "Piyasa olayı" sekmesi '
      'çizilmez, simülatöre istek gitmez', (tester) async {
    await open(
      tester,
      user: _withCodes(const {
        Permissions.instrumentCreate,
        Permissions.announcementCreate,
      }),
    );
    expect(tabs(tester), ['Varlıklar', 'Duyurular']);
    await tap(tester, find.text('Duyurular'));
    expect(visible(), ['AnnouncementsTab', 'Yeni duyuru']);
    expect(backend.simulator.statusRequests, 0);
  });

  testWidgets('FR-MOB-08 formlar kendi koduyla açılır, kodu olmayan Ana '
      'sayfaya döner', (tester) async {
    for (final (code, route, extra, page) in [
      (
        Permissions.instrumentCreate,
        Routes.newInstrument,
        null,
        InstrumentFormScreen,
      ),
      (
        Permissions.instrumentUpdate,
        Routes.editInstrument,
        thyao,
        InstrumentFormScreen,
      ),
      (
        Permissions.announcementCreate,
        Routes.newAnnouncement,
        null,
        AnnouncementFormScreen,
      ),
      (
        Permissions.announcementUpdate,
        Routes.editAnnouncement,
        announcement(1),
        AnnouncementFormScreen,
      ),
    ]) {
      for (final allowed in [true, false]) {
        // İzni olmayanın öteki yedi kodu vardır, sayfanın kendisi açılır.
        await open(
          tester,
          user: _withCodes(
            allowed ? {code} : ({...marketManager.permissions}..remove(code)),
          ),
        );
        container.read(routerProvider).go(route, extra: extra);
        await tester.pumpAndSettle();
        final reason = '$route, izinli: $allowed';
        expect(
          find.byType(page),
          allowed ? findsOneWidget : findsNothing,
          reason: reason,
        );
        expect(
          find.text('Bu sayfaya erişim yetkin yok'),
          allowed ? findsNothing : findsOneWidget,
          reason: reason,
        );
      }
    }
  });

  testWidgets('FR-MKT-13 satır menüsünde sadece kodu olan seçenek '
      'vardır', (tester) async {
    for (final (code, shown, hidden) in const [
      (Permissions.instrumentUpdate, 'Düzenle', 'Sil'),
      (Permissions.instrumentDelete, 'Sil', 'Düzenle'),
    ]) {
      await open(tester, user: _withCodes({code}));
      await tap(tester, find.byTooltip('THYAO seçenekleri'));
      expect(find.text(shown), findsOneWidget);
      expect(find.text(hidden), findsNothing);
    }
  });

  testWidgets('FR-MKT-13 sadece MARKET_MANAGE varken sekme yerine açıklama '
      'yazar, istek gitmez', (tester) async {
    await open(tester, user: _withCodes(const {Permissions.marketManage}));
    expect(find.text(_noTabs), findsOneWidget);
    expect(tabs(tester), isEmpty);
    expect(visible(), isEmpty);
    expect(backend.instruments.listRequests, isEmpty);
    expect(backend.simulator.statusRequests, 0);
    expect(backend.announcements.listRequests, isEmpty);
  });

  testWidgets('FR-MOB-09 Piyasa Yöneticisi Menü\'den girer, üç sekmeyi görür, '
      'açılmayan sekmenin isteği gitmez', (tester) async {
    await open(tester);
    container.read(routerProvider).pop();
    await tester.pumpAndSettle();
    await tap(tester, find.byIcon(Icons.menu));
    await tap(tester, find.text('Piyasa yönetimi'));
    expect(find.byType(MarketManagementScreen), findsOneWidget);
    expect(tabs(tester), ['Varlıklar', 'Piyasa olayı', 'Duyurular']);
    expect(visible().first, 'InstrumentsTab');
    expect(backend.simulator.statusRequests, 0);
    expect(backend.announcements.listRequests, isEmpty);

    await tap(tester, find.text('Piyasa olayı'));
    expect(visible(), ['MarketEventTab', 'Durdur', 'Uygula']);
    expect(backend.simulator.statusRequests, 1);
    expect(backend.announcements.listRequests, isEmpty);

    await tap(tester, find.text('Duyurular'));
    expect(visible(), ['AnnouncementsTab', 'Yeni duyuru', 'Düzenle', 'Sil']);
    expect(backend.announcements.listRequests, [(page: 0, size: 20)]);

    await tap(tester, find.text('Piyasa olayı'));
    expect(
      backend.simulator.statusRequests,
      2,
      reason: 'sekme her açıldığında durum okunur',
    );
  });

  testWidgets('FR-MOB-09 açık sekmenin kodu kalkınca kalan ilk sekme, hiçbiri '
      'kalmayınca Ana sayfa açılır', (tester) async {
    await open(tester);
    await tap(tester, find.text('Piyasa olayı'));
    auth.user = _withCodes(const {
      Permissions.instrumentCreate,
      Permissions.announcementCreate,
    });
    await refreshPermissions(tester, container);
    expect(tabs(tester), ['Varlıklar', 'Duyurular']);
    expect(visible(), ['InstrumentsTab', 'Varlık ekle']);

    auth.user = viewer;
    await refreshPermissions(tester, container);
    expect(find.byType(MarketManagementScreen), findsNothing);
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text('Bu sayfaya erişim yetkin yok'), findsOneWidget);
  });

  testWidgets('FR-MOB-13 geliştirici modunda izinsiz sekme ve seçenek '
      '"(geliştirici)" ile biter', (tester) async {
    await open(
      tester,
      user: _withCodes(const {Permissions.instrumentUpdate}),
      developerMode: true,
    );
    expect(tabs(tester), [
      'Varlıklar',
      'Piyasa olayı (geliştirici)',
      'Duyurular (geliştirici)',
    ]);
    // "Varlık ekle" butonu etiketlidir.
    expect(find.text('geliştirici'), findsOneWidget);
    await tap(tester, find.byTooltip('THYAO seçenekleri'));
    expect(find.text('Düzenle'), findsOneWidget);
    expect(find.text('Sil (geliştirici)'), findsOneWidget);
    await tap(tester, find.text('Düzenle'));
    container.read(routerProvider).pop();
    await tester.pumpAndSettle();

    await tap(tester, find.text('Duyurular (geliştirici)'));
    expect(find.text('geliştirici'), findsNWidgets(3));
  });

  testWidgets('FR-MOB-13 İzleyici geliştirici modunda olayı gönderir, '
      '403\'ün mesajını görür', (tester) async {
    const message = 'Bu işlem için yetkiniz yok';
    final empty = emptyApi();
    final api = FakeHttpAdapter(
      (request) => switch (request.path) {
        '/admin/simulator' ||
        '/admin/market-events' => errorAnswer(403, '1006', message),
        '/sectors' => okAnswer([
          {'id': 2, 'name': 'Bankacılık'},
        ]),
        _ => empty.fetch(request, null, null),
      },
    );
    // Gerçek repository: 403'ü oturum katmanı görsün.
    container = await pumpSession(
      tester,
      FakeAuthRepository(user: viewer),
      savedToken: 'token-1',
      settings: FakeSettingsStorage(developerMode: true),
      api: api,
    );
    unawaited(container.read(routerProvider).push(Routes.marketManagement));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Piyasa olayı (geliştirici)'));
    // Durumu okumak da yetki ister: durum yerine hata görünür.
    expect(find.text('Durdur'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(MarketEventTab),
        matching: find.text(message),
      ),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tap(tester, find.text('Sektör'));
    await tap(tester, find.text('Seç'));
    await tap(tester, find.text('Bankacılık').last);
    await tester.enterText(find.byType(TextFormField), '5');
    await tap(tester, find.widgetWithText(FilledButton, 'Uygula'));
    await tap(
      tester,
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Uygula'),
      ),
    );
    expect(
      api.requests.where((r) => r.path == '/admin/market-events'),
      hasLength(1),
      reason: 'kararı backend verir',
    );
    expect(
      find.descendant(of: find.byType(SnackBar), matching: find.text(message)),
      findsOneWidget,
    );
  });
}
