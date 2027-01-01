// P11 – Kullanıcılar ekranı testleri
import 'dart:async';

import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/models/user_filter.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/screens/users/user_form_screen.dart';
import 'package:borsalig_mobile/screens/users/user_row.dart';
import 'package:borsalig_mobile/screens/users/users_screen.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/refresh_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/fake_settings_storage.dart';
import '../../support/fake_user_repository.dart';
import '../../support/pump_session.dart';
import '../../support/test_users.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');
const _searchDelay = Duration(milliseconds: 400);

void main() {
  late FakeBackend backend;
  late FakeUserRepository repository;
  late GoRouter router;

  setUp(() {
    backend = FakeBackend();
    repository = backend.users
      ..users = [
        adminUser(31, name: 'Onur Çelik', email: 'onur@example.com'),
        adminUser(30, name: 'Derya Su', role: 'MARKET_MANAGER'),
        adminUser(29, name: 'Can Kaya', role: 'VIEWER', isActive: false),
        adminUser(1, name: 'Ada Admin', role: 'ADMIN'),
      ];
  });

  Future<void> start(
    WidgetTester tester, {
    User user = admin,
    bool developerMode = false,
  }) async {
    final container = await pumpSession(
      tester,
      FakeAuthRepository(user: user),
      savedToken: 'token-1',
      settings: FakeSettingsStorage(developerMode: developerMode),
      overrides: backend.overrides,
    );
    router = container.read(routerProvider);
  }

  Future<void> open(
    WidgetTester tester, {
    User user = admin,
    bool developerMode = false,
  }) async {
    await start(tester, user: user, developerMode: developerMode);
    unawaited(router.push(Routes.users));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump(_searchDelay);
    await tester.pumpAndSettle();
  }

  Future<void> selectRole(WidgetTester tester, String label) async {
    await tap(tester, find.byIcon(Icons.expand_more));
    await tap(tester, find.widgetWithText(MenuItemButton, label));
  }

  List<String> names(WidgetTester tester) => [
    for (final row in tester.widgetList<UserRow>(find.byType(UserRow)))
      row.user.displayName,
  ];

  Finder inRow(int id, String text) =>
      find.descendant(of: find.byKey(ValueKey(id)), matching: find.text(text));

  testWidgets('FR-USR-01 satırda ad, e-posta, rol ve pasifse rozet '
      'vardır', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    expect(names(tester), [
      'Onur Çelik',
      'Derya Su',
      'Can Kaya',
      'Ada Admin',
    ], reason: 'sıra backend\'indir');
    expect(inRow(31, 'onur@example.com'), findsOneWidget);
    expect(inRow(31, 'Yatırımcı'), findsOneWidget);
    expect(inRow(30, 'Piyasa Yöneticisi'), findsOneWidget);
    expect(inRow(29, 'Pasif'), findsOneWidget);
    expect(find.text('Pasif'), findsOneWidget, reason: 'aktif olan yazılmaz');
    expect(
      tester.getSemantics(find.byKey(const ValueKey(29))).label,
      'Can Kaya\nkullanici29@example.com\nİzleyici\nPasif',
    );
    semantics.dispose();
  });

  testWidgets('FR-USR-01 yazma bitince tek istek gider', (tester) async {
    await open(tester);
    for (final text in ['o', 'on', 'onu']) {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(repository.listRequests, hasLength(1));
    await tester.pump(_searchDelay);
    await tester.pumpAndSettle();
    expect(repository.listRequests, hasLength(2));
    expect(repository.listRequests.last.filter, const UserFilter(query: 'onu'));
    expect(names(tester), ['Onur Çelik']);

    // Klavyede "ara"ya basınca beklenmez, ikinci istek de gitmez.
    await tester.enterText(find.byType(TextField), 'can');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(names(tester), ['Can Kaya']);
    await tester.pump(_searchDelay);
    expect(repository.listRequests, hasLength(3));
  });

  testWidgets('FR-USR-01 rol koduyla süzülür, arama metni korunur', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text('Tüm roller'));
    expect(
      [
        for (final item in tester.widgetList<MenuItemButton>(
          find.byType(MenuItemButton),
        ))
          (item.child! as Text).data,
      ],
      ['Tüm roller', 'Yatırımcı', 'İzleyici', 'Piyasa Yöneticisi', 'Admin'],
    );
    await tap(tester, find.widgetWithText(MenuItemButton, 'İzleyici'));
    expect(
      repository.listRequests.last.filter,
      const UserFilter(roleCode: 'VIEWER'),
    );
    expect(names(tester), ['Can Kaya']);

    // Arama beklerken rol seçilirse yazılan metin kaybolmaz.
    await tester.enterText(find.byType(TextField), 'onur');
    await selectRole(tester, 'Yatırımcı');
    expect(
      repository.listRequests.last.filter,
      const UserFilter(query: 'onur', roleCode: 'INVESTOR'),
    );

    await selectRole(tester, 'Tüm roller');
    expect(
      repository.listRequests.last.filter,
      const UserFilter(query: 'onur'),
    );
  });

  testWidgets('FR-MOB-14 önceki aramanın geç gelen cevabı görünmez', (
    tester,
  ) async {
    await open(tester);
    final slow = repository.gate = Completer<void>();
    await search(tester, 'can');
    repository.gate = null;
    await search(tester, 'onur');
    expect(names(tester), ['Onur Çelik']);
    slow.complete();
    await tester.pumpAndSettle();
    expect(names(tester), ['Onur Çelik']);
  });

  testWidgets('FR-MOB-14 ikinci sayfa kaydırınca gelir, süzgeç değişince liste '
      'baştan başlar', (tester) async {
    repository.users = [for (var id = 45; id > 0; id--) adminUser(id)];
    await open(tester);
    expect(repository.listRequests, hasLength(1));
    await tester.fling(
      find.byType(UserRow).first,
      const Offset(0, -1500),
      3000,
    );
    await tester.pumpAndSettle();
    expect(
      [for (final request in repository.listRequests.take(2)) request.page],
      [0, 1],
    );

    await selectRole(tester, 'Yatırımcı');
    expect(repository.listRequests.last.page, 0);
    expect(names(tester).first, 'Kullanıcı 45');
  });

  testWidgets('NFR-MOB-02 ilk yüklemede arama ve süzgeç yerinde, satırlar '
      'iskelettir', (tester) async {
    await start(tester);
    final gate = repository.gate = Completer<void>();
    unawaited(router.push(Routes.users));
    await tester.pumpAndSettle();
    expect(find.byType(LoadingView), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Tüm roller'), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(LoadingView), findsNothing);
    expect(names(tester), hasLength(4));
  });

  testWidgets('NFR-MOB-02 hatada Tekrar dene listeyi yükler', (tester) async {
    repository.error = _offline;
    await open(tester);
    expect(find.byType(ErrorView), findsOneWidget);
    repository.error = null;
    await tap(tester, find.text('Tekrar dene'));
    expect(names(tester), hasLength(4));
  });

  testWidgets('NFR-MOB-02 sonuç yoksa süzgeç tek düğmeyle temizlenir', (
    tester,
  ) async {
    await open(tester);
    await selectRole(tester, 'Admin');
    await search(tester, 'yok');
    expect(find.text('Aramana uyan kullanıcı yok'), findsOneWidget);
    expect(
      find.text('Başka bir ad veya e-posta dene ya da süzgeci temizle.'),
      findsOneWidget,
    );
    await tap(tester, find.text('Süzgeci temizle'));
    expect(names(tester), hasLength(4));
    expect(find.text('yok'), findsNothing);
    expect(find.text('Tüm roller'), findsOneWidget);
  });

  testWidgets('NFR-MOB-02 aşağı çekince yenilenir, hatada satırlar '
      'kalır', (tester) async {
    await open(tester);
    Future<void> pull() async {
      await tester.fling(
        find.byType(UserRow).first,
        const Offset(0, 300),
        1000,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
    }

    final gate = repository.gate = Completer<void>();
    await pull();
    expect(find.text('Kullanıcılar yenileniyor'), findsOneWidget);
    expect(names(tester), hasLength(4));
    gate.complete();
    repository.gate = null;
    await tester.pumpAndSettle();
    expect(find.byType(RefreshBar), findsNothing);

    repository.error = _offline;
    await pull();
    await tester.pumpAndSettle();
    expect(find.text('Kullanıcılar güncellenemiyor'), findsOneWidget);
    expect(names(tester), hasLength(4));
  });

  testWidgets('FR-USR-08 "Kullanıcı ekle" USER_CREATE ister', (tester) async {
    final reader = User(
      id: 40,
      email: 'okuyan@example.com',
      displayName: 'Okuyan',
      roleCode: 'DENEME',
      permissions: const {Permissions.userRead},
    );
    await open(tester, user: reader);
    expect(names(tester), hasLength(4));
    expect(find.text('Kullanıcı ekle'), findsNothing);

    await open(tester, user: reader, developerMode: true);
    expect(find.text('Kullanıcı ekle'), findsOneWidget);
    expect(find.text('geliştirici'), findsOneWidget);

    await open(tester);
    expect(find.text('geliştirici'), findsNothing);
    await tap(tester, find.text('Kullanıcı ekle'));
    expect(find.byType(UserFormScreen), findsOneWidget);
  });

  testWidgets('FR-USR-08 yetkisi olmayan üç sayfayı da açamaz', (tester) async {
    for (final user in [investor, viewer, marketManager]) {
      await start(tester, user: user);
      for (final route in [Routes.users, Routes.newUser, Routes.user(31)]) {
        router.go(route);
        await tester.pumpAndSettle();
        expect(
          find.byType(DashboardScreen),
          findsOneWidget,
          reason: '${user.roleCode} $route',
        );
        expect(find.text('Bu sayfaya erişim yetkin yok'), findsOneWidget);
      }
    }
    expect(repository.listRequests, isEmpty);
    expect(repository.detailIds, isEmpty);
  });

  testWidgets('FR-MOB-09 Admin ana sayfadaki kısayoldan ve Menü\'den açar, '
      'diğer roller görmez', (tester) async {
    await start(tester);
    await tap(tester, find.text('Kullanıcılar'));
    expect(find.byType(UsersScreen), findsOneWidget);
    await tap(tester, find.byTooltip('Geri'));
    await tap(tester, find.byIcon(Icons.menu));
    expect(find.text('Yönetim'), findsOneWidget);
    await tap(tester, find.text('Kullanıcılar'));
    expect(find.byType(UsersScreen), findsOneWidget);

    for (final user in [investor, viewer, marketManager]) {
      await start(tester, user: user);
      expect(find.text('Kullanıcılar'), findsNothing, reason: user.roleCode);
      await tap(tester, find.byIcon(Icons.menu));
      expect(find.text('Kullanıcılar'), findsNothing, reason: user.roleCode);
    }
  });

  testWidgets('NFR-API-03 bilinmeyen rolün kodu satırda yazar', (tester) async {
    repository.users = [adminUser(7, role: 'AUDITOR')];
    await open(tester);
    expect(inRow(7, 'AUDITOR'), findsOneWidget);
  });
}
