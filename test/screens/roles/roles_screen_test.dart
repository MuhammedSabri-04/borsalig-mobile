// P12 – Roller ve yetkiler ekranı testleri
import 'dart:async';

import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/permission_group.dart';
import 'package:borsalig_mobile/models/permission_info.dart';
import 'package:borsalig_mobile/models/role.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/screens/roles/permission_group_tile.dart';
import 'package:borsalig_mobile/screens/roles/roles_screen.dart';
import 'package:borsalig_mobile/widgets/app_tabs.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/empty_api.dart';
import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/fake_role_repository.dart';
import '../../support/fake_settings_storage.dart';
import '../../support/pump_session.dart';
import '../../support/test_users.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');
const _noAnswer = 'Sunucudan cevap gelmedi. İşlem yapılmış olabilir.';
const _locked = ApiException(
  status: 422,
  code: '1004',
  message: 'Admin rolünden ROLE_MANAGE yetkisi çıkarılamaz',
);
const _saved = 'Yetkiler güncellendi';
const _warning = 'Değişiklikler kaybolacak';
const _tabNames = ['Admin', 'Piyasa Yön.', 'Yatırımcı', 'İzleyici'];

User _adminWith(Set<String> codes) => User(
  id: admin.id,
  email: admin.email,
  displayName: admin.displayName,
  roleCode: admin.roleCode,
  permissions: codes,
);

void main() {
  late FakeBackend backend;
  late FakeRoleRepository repository;
  late FakeAuthRepository auth;
  late ProviderContainer container;

  setUp(() {
    backend = FakeBackend();
    repository = backend.roles;
    auth = FakeAuthRepository(user: admin);
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> start(
    WidgetTester tester, {
    User user = admin,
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
  }

  Finder tab(String name) =>
      find.descendant(of: find.byType(AppTabs), matching: find.text(name));
  Finder box(String code) => find.widgetWithText(CheckboxListTile, code);
  final saveButton = find.byType(FilledButton);

  /// Ana sayfanın üstüne Roller'i açar ve [name] sekmesini seçer.
  Future<void> open(WidgetTester tester, [String name = 'Admin']) async {
    await start(tester);
    unawaited(container.read(routerProvider).push(Routes.roles));
    await tester.pumpAndSettle();
    expect(find.byType(RolesScreen), findsOneWidget);
    if (name != 'Admin') await tap(tester, tab(name));
  }

  int selectedTab(WidgetTester tester) =>
      tester.widget<AppTabs>(find.byType(AppTabs)).selected;
  List<int> counts(WidgetTester tester) =>
      tester.widget<AppTabs>(find.byType(AppTabs)).counts!;
  bool isChecked(WidgetTester tester, String code) =>
      tester.widget<CheckboxListTile>(box(code)).value!;
  bool isOpen(WidgetTester tester, String code) =>
      tester.widget<CheckboxListTile>(box(code)).onChanged != null;
  bool canSave(WidgetTester tester) =>
      tester.widget<FilledButton>(saveButton).enabled;

  /// Mesaj "Kaydet"in üstünde durur, süresi dolunca kalkar.
  Future<void> closeMessage(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  }

  /// Kapalı grupları açar, kutuların hepsi ekrana gelir.
  Future<void> expandAll(WidgetTester tester) async {
    for (final group in PermissionGroup.values) {
      final tile = find.widgetWithText(PermissionGroupTile, group.label);
      final boxes = find.descendant(
        of: tile,
        matching: find.byType(CheckboxListTile),
      );
      if (boxes.evaluate().isEmpty) await tap(tester, find.text(group.label));
    }
  }

  /// Ekrandaki kutular: grup → kodlar.
  Map<String, List<String>> shownCodes(WidgetTester tester) => {
    for (final tile in tester.widgetList<PermissionGroupTile>(
      find.byType(PermissionGroupTile),
    ))
      tile.group.label: [for (final info in tile.permissions) info.code],
  };

  testWidgets('FR-ROLE-01 dört rol adı ve yetki sayısıyla görünür, rol '
      'eklenmez ve silinmez', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    final tabs = tester.widget<AppTabs>(find.byType(AppTabs));
    expect(tabs.labels, _tabNames);
    expect(tabs.counts, [15, 10, 8, 1]);
    for (final text in ['15', '10', '8', '1']) {
      expect(tab(text), findsOneWidget);
    }
    expect(tester.getSize(find.byType(AppTabs)).height, 72);

    // Ekran okuyucu kısaltmayı değil tam adı okur.
    expect(
      tester.getSemantics(find.bySemanticsLabel('Piyasa Yöneticisi, 10 yetki')),
      isSemantics(isSelected: false, isButton: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Admin, 15 yetki')),
      isSemantics(isSelected: true, isButton: true),
    );
    expect(find.bySemanticsLabel('Piyasa Yön.'), findsNothing);

    // Üst bandın simgeleri dışında tek buton "Kaydet"tir.
    expect(
      [
        for (final button in tester.widgetList(
          find.byWidgetPredicate(
            (widget) =>
                widget is FilledButton ||
                widget is OutlinedButton ||
                widget is TextButton,
          ),
        ))
          ((button as ButtonStyleButton).child! as Text).data,
      ],
      ['Kaydet'],
    );
    semantics.dispose();
  });

  testWidgets('FR-ROLE-02 22 kod beş grupta, açıklaması ve koduyla '
      'görünür', (tester) async {
    await open(tester);
    await expandAll(tester);
    expect(shownCodes(tester), {
      for (final group in PermissionGroup.values)
        group.label: group.codes.toList(),
    });
    for (final info in permissionInfos) {
      final row = box(info.code);
      expect(row, findsOneWidget);
      expect(
        find.descendant(of: row, matching: find.text(info.description)),
        findsOneWidget,
      );
      expect(tester.getSize(row).height, greaterThanOrEqualTo(54));
    }
  });

  testWidgets('FR-ROLE-02 başlıkta seçili ve toplam sayı vardır, seçili kodu '
      'olan grup açık başlar', (tester) async {
    await open(tester, 'İzleyici');
    List<String> headers() => [
      for (final tile in tester.widgetList<ExpansionTile>(
        find.byType(ExpansionTile),
      ))
        ((tile.title as Row).children.last as Text).data!,
    ];
    expect(headers(), ['0 / 5', '0 / 5', '0 / 3', '1 / 3', '0 / 6']);
    expect(find.byType(CheckboxListTile), findsNWidgets(3));
    expect(isChecked(tester, Permissions.leagueRead), isTrue);
    expect(isChecked(tester, Permissions.leagueJoin), isFalse);

    // Sayı, kutu değişince hemen değişir; başlığa basınca grup kapanır.
    await tap(tester, box(Permissions.leagueJoin));
    expect(headers()[3], '2 / 3');
    await tap(tester, find.text('Lig'));
    expect(find.byType(CheckboxListTile), findsNothing);
    await tap(tester, find.text('Emir ve portföy'));
    expect(find.byType(CheckboxListTile), findsNWidgets(3));
  });

  testWidgets('FR-ROLE-02 rol değişince gruplar yeni role göre açılır', (
    tester,
  ) async {
    await open(tester, 'İzleyici');
    await tap(tester, find.text('Lig'));
    await tap(tester, tab('Yatırımcı'));
    expect(box(Permissions.leagueRead), findsOneWidget);
    expect(box(Permissions.orderCreate), findsOneWidget);
    expect(box(Permissions.userRead), findsNothing);
    await tap(tester, tab('İzleyici'));
    expect(box(Permissions.leagueRead), findsOneWidget);
    expect(box(Permissions.orderCreate), findsNothing);
  });

  testWidgets('FR-ROLE-02 backend\'in yeni kodu "Diğer"in sonundadır ve '
      'kaydedince kaybolmaz', (tester) async {
    const added = PermissionInfo(code: 'AUDIT_READ', description: 'Denetim');
    repository
      ..permissions = [...permissionInfos, added]
      ..roles = [
        for (final role in initialRoles())
          Role(
            id: role.id,
            code: role.code,
            // İkinci kodun açıklaması da gelmiyor, ekranda görünmez.
            permissions: {...role.permissions, 'AUDIT_READ', 'AUDIT_WRITE'},
          ),
      ];
    await open(tester, 'İzleyici');
    expect(shownCodes(tester)['Diğer']!.last, 'AUDIT_READ');
    expect(isChecked(tester, 'AUDIT_READ'), isTrue);
    expect(find.text('1 / 7'), findsOneWidget);

    await tap(tester, box(Permissions.leagueRead));
    await tap(tester, saveButton);
    expect(repository.updates.single.codes, ['AUDIT_READ', 'AUDIT_WRITE']);
  });

  testWidgets('FR-ROLE-03 "Kaydet" sadece değişiklik varken açıktır', (
    tester,
  ) async {
    await open(tester, 'Yatırımcı');
    expect(canSave(tester), isFalse);
    await tap(tester, box(Permissions.orderCreate));
    expect(isChecked(tester, Permissions.orderCreate), isFalse);
    expect(canSave(tester), isTrue);
    // İstek atılmadı, sekmedeki sayı backend'dekidir.
    expect(repository.updates, isEmpty);
    expect(counts(tester), [15, 10, 8, 1]);

    await tap(tester, box(Permissions.orderCreate));
    expect(canSave(tester), isFalse);
    await tap(tester, find.byTooltip('Geri'));
    expect(find.text(_warning), findsNothing);
    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('FR-ROLE-03 kodların tamamı gider, ekran cevaptaki role göre '
      'çizilir', (tester) async {
    await open(tester, 'Yatırımcı');
    await tap(tester, box(Permissions.orderCreate));
    await tap(tester, saveButton);
    expect(repository.updates.single.roleId, 3);
    expect(repository.updates.single.codes, [
      Permissions.orderCancel,
      Permissions.portfolioRead,
      Permissions.leagueCreate,
      Permissions.leagueJoin,
      Permissions.leagueRead,
      Permissions.watchlistManage,
      Permissions.alertManage,
    ]);
    expect(find.text(_saved), findsOneWidget);
    expect(counts(tester), [15, 10, 7, 1]);
    expect(isChecked(tester, Permissions.orderCreate), isFalse);
    expect(canSave(tester), isFalse);

    // Kaydedilen seçim artık değişiklik değildir.
    await tap(tester, find.byTooltip('Geri'));
    expect(find.text(_warning), findsNothing);
    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('FR-ROLE-03 cevap gönderilenden farklıysa kutular cevaba göre '
      'çizilir', (tester) async {
    await open(tester, 'İzleyici');
    await tap(tester, box(Permissions.leagueJoin));
    repository.savedPermissions = const {Permissions.leagueCreate};
    await tap(tester, saveButton);
    expect(
      [
        for (final code in PermissionGroup.league.codes)
          isChecked(tester, code),
      ],
      [true, false, false],
    );
    expect(counts(tester), [15, 10, 8, 1]);
    expect(canSave(tester), isFalse);
  });

  testWidgets('FR-ROLE-03 boş liste de kaydedilir', (tester) async {
    await open(tester, 'İzleyici');
    await tap(tester, box(Permissions.leagueRead));
    await tap(tester, saveButton);
    expect(repository.updates.single.codes, isEmpty);
    expect(counts(tester), [15, 10, 8, 0]);
  });

  testWidgets('FR-ROLE-03 kaydederken sekmeler ve kutular kapalıdır, ikinci '
      'dokunuş istek atmaz', (tester) async {
    await open(tester, 'Yatırımcı');
    await tap(tester, box(Permissions.orderCreate));
    repository.gate = Completer();
    // İki dokunuş arasında ekran yeniden çizilmez.
    await tester.tap(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    expect(find.text('Kaydediliyor'), findsOneWidget);
    expect(canSave(tester), isFalse);
    expect(isOpen(tester, Permissions.orderCancel), isFalse);

    await tap(tester, tab('İzleyici'));
    expect(selectedTab(tester), 2);
    expect(find.text(_warning), findsNothing);

    repository.gate!.complete();
    await tester.pumpAndSettle();
    expect(repository.updates, hasLength(1));
    expect(isOpen(tester, Permissions.orderCancel), isTrue);
    await tap(tester, tab('İzleyici'));
    expect(selectedTab(tester), 3);
  });

  testWidgets('FR-ROLE-03 kaydedilmemiş değişiklik varken geri basınca '
      'sorulur', (tester) async {
    await open(tester, 'Yatırımcı');
    await tap(tester, box(Permissions.orderCreate));
    for (final goBack in [
      () => tap(tester, find.byTooltip('Geri')),
      () async {
        // Telefonun kendi geri tuşu.
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      },
    ]) {
      await goBack();
      expect(find.text(_warning), findsOneWidget);
      expect(
        find.text('Yatırımcı rolündeki değişiklikleri kaydetmedin.'),
        findsOneWidget,
      );
      await tap(tester, find.text('Vazgeç'));
      expect(find.byType(RolesScreen), findsOneWidget);
      expect(isChecked(tester, Permissions.orderCreate), isFalse);
      expect(canSave(tester), isTrue);
    }
    await tap(tester, find.byTooltip('Geri'));
    await tap(tester, find.text('Değişiklikleri sil'));
    expect(find.byType(RolesScreen), findsNothing);
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(repository.updates, isEmpty);
  });

  testWidgets('FR-ROLE-03 kaydedilmemiş değişiklik varken başka role '
      'geçerken sorulur', (tester) async {
    await open(tester, 'Yatırımcı');
    await tap(tester, box(Permissions.orderCreate));
    await tap(tester, tab('İzleyici'));
    expect(find.text(_warning), findsOneWidget);
    await tap(tester, find.text('Vazgeç'));
    expect(selectedTab(tester), 2);
    expect(isChecked(tester, Permissions.orderCreate), isFalse);

    // Açık sekmeye basmak bir şey değiştirmez, sorulmaz.
    await tap(tester, tab('Yatırımcı'));
    expect(find.text(_warning), findsNothing);

    await tap(tester, tab('İzleyici'));
    await tap(tester, find.text('Değişiklikleri sil'));
    expect(selectedTab(tester), 3);
    expect(canSave(tester), isFalse);
    await tap(tester, tab('Yatırımcı'));
    expect(isChecked(tester, Permissions.orderCreate), isTrue);
    expect(repository.updates, isEmpty);
  });

  testWidgets('FR-ROLE-03 kaydederken geri sormadan çıkar, kayıt tamamlanır '
      've sonucu görünür', (tester) async {
    for (final (error, message) in [(null, _saved), (_offline, _noAnswer)]) {
      await open(tester, 'Yatırımcı');
      await tap(tester, box(Permissions.orderCreate));
      repository
        ..gate = Completer()
        ..writeError = error;
      await tap(tester, saveButton);
      await tap(tester, find.byTooltip('Geri'));
      expect(find.text(_warning), findsNothing);
      expect(find.byType(RolesScreen), findsNothing);
      expect(find.text(message), findsNothing);

      repository.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(repository.updates, hasLength(1));
      repository
        ..gate = null
        ..roles = initialRoles()
        ..updates.clear();
    }
  });

  testWidgets('FR-ROLE-03 sayfa yeniden açılınca roller yeniden okunur', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.byTooltip('Geri'));
    // Başka bir Admin değiştirdi.
    await repository.updatePermissions(4, const []);
    unawaited(container.read(routerProvider).push(Routes.roles));
    await tester.pumpAndSettle();
    expect((repository.roleRequests, repository.permissionRequests), (2, 2));
    expect(counts(tester), [15, 10, 8, 0]);
  });

  testWidgets('FR-ROLE-03 cevap gelmezse seçim kalır, aynı liste yeniden '
      'kaydedilir', (tester) async {
    await open(tester, 'Yatırımcı');
    await tap(tester, box(Permissions.orderCreate));
    repository.writeError = _offline;
    await tap(tester, saveButton);
    expect(find.text(_noAnswer), findsOneWidget);
    expect(isChecked(tester, Permissions.orderCreate), isFalse);
    expect(counts(tester), [15, 10, 8, 1]);
    expect(canSave(tester), isTrue);

    await closeMessage(tester);
    repository.writeError = null;
    await tap(tester, saveButton);
    expect(repository.updates, hasLength(2));
    expect(repository.updates.first.codes, repository.updates.last.codes);
    expect(counts(tester), [15, 10, 7, 1]);
  });

  testWidgets('FR-ROLE-04 kendi rolü kaydedilince menüsü hemen değişir, başka '
      'rolde yetkiler okunmaz', (tester) async {
    await open(tester, 'İzleyici');
    auth.meRequests.clear();
    await tap(tester, box(Permissions.leagueRead));
    await tap(tester, saveButton);
    expect(auth.meRequests, isEmpty);

    await closeMessage(tester);
    await tap(tester, tab('Admin'));
    await tap(tester, box(Permissions.userRead));
    auth.user = _adminWith(
      admin.permissions.difference({Permissions.userRead}),
    );
    await tap(tester, saveButton);
    expect(auth.meRequests, hasLength(1));
    await tap(tester, find.byTooltip('Geri'));
    expect(find.text('Roller ve yetkiler'), findsOneWidget);
    expect(find.text('Kullanıcılar'), findsNothing);
  });

  testWidgets('FR-ROLE-05 Admin\'de ROLE_MANAGE işaretli ve kilitlidir, diğer '
      'rollerde açıktır', (tester) async {
    const note = 'Admin bu yetkiyi kaybedemez';
    await open(tester);
    expect(isChecked(tester, Permissions.roleManage), isTrue);
    expect(isOpen(tester, Permissions.roleManage), isFalse);
    expect(isOpen(tester, Permissions.userRead), isTrue);
    expect(
      find.descendant(
        of: box(Permissions.roleManage),
        matching: find.text(note),
      ),
      findsOneWidget,
    );
    await tap(tester, box(Permissions.roleManage));
    expect(canSave(tester), isFalse);

    for (final name in _tabNames.skip(1)) {
      await tap(tester, tab(name));
      await expandAll(tester);
      expect(isOpen(tester, Permissions.roleManage), isTrue, reason: name);
      expect(isChecked(tester, Permissions.roleManage), isFalse);
      expect(find.text(note), findsNothing);
    }
  });

  testWidgets('FR-ROLE-05 backend\'in 422 mesajı aynen görünür, seçim '
      'kalır', (tester) async {
    await open(tester);
    await tap(tester, box(Permissions.reportRead));
    repository.writeError = _locked;
    await tap(tester, saveButton);
    expect(find.text(_locked.message), findsOneWidget);
    expect(isChecked(tester, Permissions.reportRead), isFalse);
    expect(canSave(tester), isTrue);
  });

  testWidgets('FR-ROLE-06 yetkisi olmayan menüde görmez, sayfayı da '
      'açamaz', (tester) async {
    for (final user in [investor, viewer, marketManager]) {
      await start(tester, user: user);
      expect(find.text('Roller ve yetkiler'), findsNothing);
      await tap(tester, find.byIcon(Icons.menu));
      expect(find.text('Roller ve yetkiler'), findsNothing);
      container.read(routerProvider).go(Routes.roles);
      await tester.pumpAndSettle();
      expect(
        find.byType(DashboardScreen),
        findsOneWidget,
        reason: user.roleCode,
      );
      expect(find.text('Bu sayfaya erişim yetkin yok'), findsOneWidget);
    }
    expect(repository.roleRequests, 0);
  });

  testWidgets('FR-MOB-09 Admin ana sayfadaki kısayoldan ve Menü\'den '
      'açar', (tester) async {
    await start(tester);
    await tap(tester, find.text('Roller ve yetkiler'));
    expect(find.byType(RolesScreen), findsOneWidget);
    await tap(tester, find.byTooltip('Geri'));
    await tap(tester, find.byIcon(Icons.menu));
    await tap(tester, find.text('Roller ve yetkiler'));
    expect(find.byType(RolesScreen), findsOneWidget);
  });

  testWidgets('FR-MOB-13 geliştirici modunda sayfa yetkisiz açılır, 403\'ün '
      'mesajı görünür', (tester) async {
    const message = 'Bu işlem için yetkiniz yok';
    final empty = emptyApi();
    container = await pumpSession(
      tester,
      FakeAuthRepository(user: investor),
      savedToken: 'token-1',
      settings: FakeSettingsStorage(developerMode: true),
      // Gerçek repository: 403'ü oturum katmanı görsün.
      api: FakeHttpAdapter(
        (request) => switch (request.path) {
          '/admin/roles' ||
          '/admin/permissions' => errorAnswer(403, '1006', message),
          _ => empty.fetch(request, null, null),
        },
      ),
    );
    unawaited(container.read(routerProvider).push(Routes.roles));
    await tester.pumpAndSettle();
    expect(find.byType(RolesScreen), findsOneWidget);
    expect(find.byType(ErrorView), findsOneWidget);
    expect(
      find.descendant(of: find.byType(SnackBar), matching: find.text(message)),
      findsOneWidget,
    );
  });

  testWidgets('FR-MOB-06 sayfa açıkken ROLE_MANAGE kalkarsa değişiklik '
      'sorulmadan Ana sayfa açılır', (tester) async {
    await open(tester, 'Yatırımcı');
    await tap(tester, box(Permissions.orderCreate));
    auth.user = viewer;
    await refreshPermissions(tester, container);
    expect(find.text(_warning), findsNothing);
    expect(find.byType(RolesScreen), findsNothing);
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text('Bu sayfaya erişim yetkin yok'), findsOneWidget);
  });

  testWidgets('NFR-MOB-02 okunurken gösterge, iki istekten biri hata alırsa '
      'sadece hata görünür', (tester) async {
    await start(tester);
    repository.gate = Completer();
    unawaited(container.read(routerProvider).push(Routes.roles));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(LoadingView),
        matching: find.text('Yükleniyor'),
      ),
      findsOneWidget,
    );
    expect(find.byType(AppTabs), findsNothing);

    repository.permissionsError = _offline;
    repository.gate!.complete();
    repository.gate = null;
    await tester.pumpAndSettle();
    expect(find.byType(AppTabs), findsOneWidget);

    await tap(tester, find.byTooltip('Geri'));
    unawaited(container.read(routerProvider).push(Routes.roles));
    await tester.pumpAndSettle();
    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text(_offline.message), findsOneWidget);
    expect(find.byType(AppTabs), findsNothing);
    expect(find.byType(PermissionGroupTile), findsNothing);
    expect(find.text('Kaydet'), findsNothing);

    repository.permissionsError = null;
    await tap(tester, find.text('Tekrar dene'));
    expect(counts(tester), [15, 10, 8, 1]);
  });
}
