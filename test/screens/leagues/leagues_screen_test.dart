// P07 – Ligler ekranı testleri
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/screens/leagues/join_league_screen.dart';
import 'package:borsalig_mobile/screens/leagues/league_detail_screen.dart';
import 'package:borsalig_mobile/screens/leagues/league_form_screen.dart';
import 'package:borsalig_mobile/screens/leagues/league_row.dart';
import 'package:borsalig_mobile/widgets/action_bar.dart';
import 'package:borsalig_mobile/widgets/app_tabs.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/permission_gate.dart';
import 'package:borsalig_mobile/widgets/refresh_bar.dart';
import 'package:borsalig_mobile/widgets/skeleton_row.dart';
import 'package:borsalig_mobile/widgets/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/fake_settings_storage.dart';
import '../../support/pump_app.dart';
import '../../support/pump_session.dart';
import '../../support/test_league_data.dart';
import '../../support/test_users.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');

void main() {
  late FakeBackend backend;

  setUp(() {
    backend = FakeBackend();
    backend.leagues.leagues = [
      league(125, name: 'Kış Ligi'),
      league(124, name: 'Kampüs Ligi', status: 'ACTIVE'),
      league(123, name: 'Sonbahar Ligi', status: 'FINISHED'),
      league(
        122,
        name: 'Ayrıldığım lig',
        status: 'ACTIVE',
        leftAt: DateTime(2027, 1, 5, 12),
      ),
      league(121, name: 'Yabancı lig', role: null),
    ];
  });

  Future<ProviderContainer> open(
    WidgetTester tester, {
    User user = investor,
    bool developerMode = false,
    Size size = normalPhone,
    bool settle = true,
  }) async {
    final container = await pumpSession(
      tester,
      FakeAuthRepository(user: user),
      savedToken: 'token-1',
      size: size,
      settings: FakeSettingsStorage(developerMode: developerMode),
      overrides: backend.overrides,
    );
    // Ana sayfanın lig isteği sayılmaz.
    backend.leagues.listRequests.clear();
    container.read(routerProvider).go(Routes.leagues);
    settle ? await tester.pumpAndSettle() : await tester.pump();
    return container;
  }

  Finder rowOf(String name) => find.byWidgetPredicate(
    (widget) => widget is LeagueRow && widget.league.name == name,
  );

  List<String> names(WidgetTester tester) => [
    for (final row in tester.widgetList<LeagueRow>(find.byType(LeagueRow)))
      row.league.name,
  ];

  List<String> scopes() => [
    for (final request in backend.leagues.listRequests) request.scope,
  ];

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('FR-LGE-10 Liglerim ayrılınan ligi de içerir, Tüm ligler '
      'hepsini', (tester) async {
    await open(tester);
    expect(names(tester), [
      'Kış Ligi',
      'Kampüs Ligi',
      'Sonbahar Ligi',
      'Ayrıldığım lig',
    ]);
    await tap(tester, 'Tüm ligler');
    expect(names(tester).last, 'Yabancı lig');
    expect(scopes(), ['mine', 'all']);
  });

  testWidgets('FR-LGE-10 satırda tarihler, bakiye ve üye sayısı yazar', (
    tester,
  ) async {
    await open(tester);
    expect(
      [
        for (final text in tester.widgetList<Text>(
          find.descendant(of: rowOf('Kış Ligi'), matching: find.byType(Text)),
        ))
          text.data,
      ],
      [
        'Kış Ligi',
        'Başlamadı',
        '04.01.2027 – 29.01.2027',
        'Başlangıç 100.000,00 ₺, 3 üye',
      ],
    );
    expect(find.text('Ayrıldın'), findsOneWidget);
    expect(
      find.descendant(
        of: rowOf('Ayrıldığım lig'),
        matching: find.text('Ayrıldın'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('FR-LGE-25 durum rozetinin metni ve rengi', (tester) async {
    backend.leagues.leagues = [
      ...backend.leagues.leagues.take(3),
      league(100, name: 'Tuhaf lig', status: 'PAUSED'),
    ];
    await open(tester);
    expect(
      [
        for (final badge in tester.widgetList<StatusBadge>(
          find.byType(StatusBadge),
        ))
          (badge.label, badge.tone),
      ],
      [
        ('Başlamadı', BadgeTone.yellow),
        ('Devam ediyor', BadgeTone.green),
        ('Bitti', BadgeTone.gray),
        ('PAUSED', BadgeTone.gray),
      ],
    );
  });

  testWidgets('FR-LGE-11 satıra dokununca lig detayı açılır', (tester) async {
    await open(tester);
    await tester.tap(rowOf('Kampüs Ligi'));
    await tester.pumpAndSettle();
    final screen = tester.widget<LeagueDetailScreen>(
      find.byType(LeagueDetailScreen),
    );
    expect(screen.id, 124);
  });

  testWidgets('FR-LGE-20 İzleyici sekme ve buton olmadan bütün ligleri '
      'görür', (tester) async {
    await open(tester, user: viewer);
    expect(find.byType(AppTabs), findsNothing);
    expect(find.byType(ActionBar), findsNothing);
    expect(find.text('Lig oluştur'), findsNothing);
    expect(find.text('Koduyla katıl'), findsNothing);
    expect(names(tester), hasLength(5));
    expect(scopes(), ['all']);
  });

  testWidgets('FR-LGE-01 iki buton kendi sayfasını açar', (tester) async {
    await open(tester);
    await tap(tester, 'Koduyla katıl');
    expect(find.byType(JoinLeagueScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(tester, 'Lig oluştur');
    final form = tester.widget<LeagueFormScreen>(find.byType(LeagueFormScreen));
    expect(form.leagueId, isNull);
  });

  testWidgets('FR-LGE-20 tek yetkisi olan kullanıcının butonu tam '
      'genişliktedir', (tester) async {
    for (final (code, label) in [
      (Permissions.leagueJoin, 'Koduyla katıl'),
      (Permissions.leagueCreate, 'Lig oluştur'),
    ]) {
      await open(
        tester,
        user: User(
          id: 31,
          email: 'x@example.com',
          displayName: 'Tek yetki',
          roleCode: 'INVESTOR',
          permissions: {Permissions.leagueRead, code},
        ),
      );
      final button = find.descendant(
        of: find.byType(ActionBar),
        matching: find.bySubtype<ButtonStyleButton>(),
      );
      expect(button, findsOneWidget, reason: label);
      expect(find.text(label), findsOneWidget);
      expect(tester.getSize(button).width, 350, reason: label);
    }
  });

  testWidgets('FR-MOB-13 geliştirici modunda butonlar işaretli görünür, '
      'Liglerim görünmez', (tester) async {
    await open(tester, user: viewer, developerMode: true);
    expect(
      find.descendant(
        of: find.byType(ActionBar),
        matching: find.byType(DeveloperTag),
      ),
      findsNWidgets(2),
    );
    expect(find.text('Liglerim'), findsNothing);
    final widths = [
      for (final label in ['Koduyla katıl', 'Lig oluştur'])
        tester
            .getSize(
              find.ancestor(
                of: find.text(label),
                matching: find.bySubtype<ButtonStyleButton>(),
              ),
            )
            .width,
    ];
    expect(widths, [169, 169]);
  });

  testWidgets('FR-MOB-14 kaydırınca sonraki sayfa yüklenir', (tester) async {
    backend.leagues.leagues = manyLeagues(45);
    await open(tester);
    expect(backend.leagues.listRequests, hasLength(1));
    await tester.scrollUntilVisible(
      rowOf('Lig 1'),
      600,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      [for (final request in backend.leagues.listRequests) request.page],
      [0, 1, 2],
    );
  });

  testWidgets('NFR-MOB-02 yüklenirken iskelet, hatada Tekrar dene', (
    tester,
  ) async {
    backend.leagues.error = _offline;
    await open(tester, settle: false);
    expect(find.byType(SkeletonRow), findsWidgets);
    await tester.pumpAndSettle();
    expect(find.byType(ErrorView), findsOneWidget);
    backend.leagues.error = null;
    await tap(tester, 'Tekrar dene');
    expect(names(tester), hasLength(4));
  });

  testWidgets('NFR-MOB-02 iki sekmenin boş metni', (tester) async {
    backend.leagues.leagues = [];
    await open(tester);
    expect(find.text('Henüz bir lige üye değilsin'), findsOneWidget);
    expect(find.text('Lig kur veya davet koduyla katıl'), findsOneWidget);
    await tap(tester, 'Tüm ligler');
    expect(find.text('Henüz lig yok'), findsOneWidget);
  });

  testWidgets('FR-LGE-10 aşağı çekince liste yenilenir, hatada satırlar '
      'kalır', (tester) async {
    await open(tester);
    backend.leagues.error = _offline;
    await tester.fling(rowOf('Kış Ligi'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(scopes(), ['mine', 'mine']);
    expect(names(tester), hasLength(4));
    expect(find.byType(StaleBar), findsOneWidget);
    expect(find.text('Ligler güncellenemiyor'), findsOneWidget);
  });

  testWidgets('NFR-MOB-01 yatay telefonda butonlar listeyle birlikte kayar', (
    tester,
  ) async {
    backend.leagues.leagues = manyLeagues(10);
    await open(tester, size: landscapePhone);
    expect(find.byType(ActionBar), findsNothing);
    expect(find.text('Lig oluştur').hitTestable(), findsOneWidget);
    await tester.drag(rowOf('Lig 10'), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Lig oluştur').hitTestable(), findsNothing);
  });
}
