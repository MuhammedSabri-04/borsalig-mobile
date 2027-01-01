// P04 – Menü öğesi testleri, P06 – gerçek menü, P08 – takip ve alarm,
// P10 – Profil ve Ayarlar, P11 – Kullanıcılar, P12 – Roller,
// P13 – Piyasa yönetimi, P14 – Raporlar
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/providers/permission_providers.dart';
import 'package:borsalig_mobile/screens/menu/menu_items.dart';
import 'package:borsalig_mobile/screens/menu/menu_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_settings_storage.dart';
import '../../support/pump_app.dart';
import '../../support/test_users.dart';

const _items = [
  MenuItem(
    section: MenuSection.management,
    label: 'Piyasa yönetimi',
    icon: Icons.tune,
    route: '/market',
    anyOf: {Permissions.marketManage, Permissions.announcementCreate},
  ),
  MenuItem(
    section: MenuSection.operations,
    label: 'Emirlerim',
    icon: Icons.receipt_long_outlined,
    route: '/orders',
    anyOf: {Permissions.portfolioRead},
  ),
  MenuItem(
    section: MenuSection.account,
    label: 'Profil',
    icon: Icons.person_outline,
    route: '/profile',
  ),
];

void main() {
  Map<String, List<String>> visible(
    Set<String> owned, {
    bool developerMode = false,
  }) => {
    for (final MapEntry(:key, :value) in visibleSections(
      _items,
      owned,
      developerMode: developerMode,
    ).entries)
      key.label: [for (final item in value) item.label],
  };

  Future<void> pumpMenu(
    WidgetTester tester, {
    List<MenuItem> items = _items,
    bool developerMode = false,
  }) => pumpApp(
    tester,
    MenuScreen(items: items),
    settings: FakeSettingsStorage(developerMode: developerMode),
    overrides: [
      currentUserProvider.overrideWithValue(viewer),
      permissionsProvider.overrideWithValue(viewer.permissions),
    ],
  );

  /// Uygulamanın gerçek menüsünde kullanıcının gördükleri.
  List<String> labels(User user) => [
    for (final items in visibleSections(
      menuItems,
      user.permissions,
      developerMode: false,
    ).values)
      for (final item in items) item.label,
  ];

  test('FR-PRT-08 Yatırımcının menüsünde Emirlerim var, İzleyicide yok', () {
    expect(labels(investor), contains('Emirlerim'));
    expect(labels(viewer), isNot(contains('Emirlerim')));
  });

  test('FR-MOB-09 İşlemler sırası: emirler, takip, alarmlar', () {
    expect(labels(investor).take(3), [
      'Emirlerim',
      'Takip ettiklerim',
      'Fiyat alarmları',
    ]);
  });

  test('FR-MOB-09 Hesap bölümünü her rol görür', () {
    for (final user in [investor, viewer, marketManager, admin]) {
      final account = visibleSections(
        menuItems,
        user.permissions,
        developerMode: false,
      )[MenuSection.account]!;
      expect(
        [for (final item in account) (item.label, item.route)],
        [('Profil', '/profile'), ('Ayarlar', '/settings')],
        reason: user.roleCode,
      );
    }
  });

  test('FR-WCH-08 "Takip ettiklerim" sadece Yatırımcının menüsündedir', () {
    expect(labels(investor), contains('Takip ettiklerim'));
    for (final user in [viewer, marketManager, admin]) {
      expect(
        labels(user),
        isNot(contains('Takip ettiklerim')),
        reason: user.roleCode,
      );
    }
  });

  test('FR-ALR-09 "Fiyat alarmları" sadece Yatırımcının menüsündedir', () {
    expect(labels(investor), contains('Fiyat alarmları'));
    for (final user in [viewer, marketManager, admin]) {
      expect(
        labels(user),
        isNot(contains('Fiyat alarmları')),
        reason: user.roleCode,
      );
    }
  });

  test('FR-USR-08 "Kullanıcılar" sadece Adminin menüsündedir', () {
    final management = visibleSections(
      menuItems,
      admin.permissions,
      developerMode: false,
    )[MenuSection.management]!;
    expect([
      for (final item in management) (item.label, item.route),
    ], contains(('Kullanıcılar', '/users')));
    for (final user in [investor, viewer, marketManager]) {
      expect(
        labels(user),
        isNot(contains('Kullanıcılar')),
        reason: user.roleCode,
      );
    }
  });

  test('FR-ROLE-06 "Roller ve yetkiler" sadece ROLE_MANAGE ile görünür, '
      '"Kullanıcılar"dan sonradır', () {
    List<(String, String)> management(Set<String> codes) => [
      for (final item
          in visibleSections(
                menuItems,
                codes,
                developerMode: false,
              )[MenuSection.management] ??
              const <MenuItem>[])
        (item.label, item.route),
    ];
    const roles = ('Roller ve yetkiler', '/roles');
    expect(management(const {Permissions.roleManage}), [roles]);
    expect(management(admin.permissions).take(2), [
      ('Kullanıcılar', '/users'),
      roles,
    ]);
    for (final user in [investor, viewer, marketManager]) {
      expect(management(user.permissions), isNot(contains(roles)));
    }
  });

  test('FR-MKT-13 FR-SIM-11 FR-ANN-05 "Piyasa yönetimi" sekiz koddan her '
      'biriyle görünür, "Roller ve yetkiler"den sonradır', () {
    List<(String, String)> management(Set<String> codes) => [
      for (final item
          in visibleSections(
                menuItems,
                codes,
                developerMode: false,
              )[MenuSection.management] ??
              const <MenuItem>[])
        (item.label, item.route),
    ];
    const market = ('Piyasa yönetimi', '/market-management');
    for (final code in const [
      Permissions.instrumentCreate,
      Permissions.instrumentUpdate,
      Permissions.instrumentDelete,
      Permissions.marketEventTrigger,
      Permissions.announcementCreate,
      Permissions.announcementUpdate,
      Permissions.announcementDelete,
      Permissions.marketManage,
    ]) {
      expect(management({code}), [market], reason: code);
    }
    expect(
      [for (final (label, _) in management(admin.permissions)) label],
      ['Kullanıcılar', 'Roller ve yetkiler', 'Piyasa yönetimi', 'Raporlar'],
    );
    expect(management(marketManager.permissions).first, market);
    for (final user in [investor, viewer]) {
      expect(management(user.permissions), isEmpty, reason: user.roleCode);
    }
  });

  test('FR-RPT-04 "Raporlar" sadece REPORT_READ ile görünür, Yönetim\'in son '
      'öğesidir', () {
    List<(String, String)> management(Set<String> codes) => [
      for (final item
          in visibleSections(
                menuItems,
                codes,
                developerMode: false,
              )[MenuSection.management] ??
              const <MenuItem>[])
        (item.label, item.route),
    ];
    const reports = ('Raporlar', '/reports');
    expect(management(const {Permissions.reportRead}), [reports]);
    for (final user in [marketManager, admin]) {
      expect(management(user.permissions).last, reports);
    }
    for (final user in [investor, viewer]) {
      expect(management(user.permissions), isNot(contains(reports)));
    }
  });

  test('FR-MOB-09 öğeler koda göre süzülür, boş bölüm yazılmaz', () {
    expect(visible({Permissions.portfolioRead}), {
      'İşlemler': ['Emirlerim'],
      'Hesap': ['Profil'],
    });
    expect(visible({Permissions.announcementCreate}), {
      'Yönetim': ['Piyasa yönetimi'],
      'Hesap': ['Profil'],
    });
    expect(visible(const {}), {
      'Hesap': ['Profil'],
    });
  });

  test('FR-MOB-13 geliştirici modunda bütün öğeler görünür', () {
    expect(visible(const {}, developerMode: true).keys, [
      'İşlemler',
      'Yönetim',
      'Hesap',
    ]);
  });

  testWidgets('FR-MOB-09 Menü sadece izinli öğeleri çizer', (tester) async {
    await pumpMenu(tester);
    expect(find.text('Can Kaya · İzleyici'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
    expect(find.text('Yönetim'), findsNothing);
    expect(find.text('geliştirici'), findsNothing);
  });

  testWidgets('FR-MOB-13 izinsiz öğe geliştirici modunda işaretlidir', (
    tester,
  ) async {
    await pumpMenu(tester, developerMode: true);
    expect(find.text('Emirlerim'), findsOneWidget);
    expect(find.text('geliştirici'), findsNWidgets(2));
  });

  testWidgets('FR-MOB-09 öğe yokken açıklama görünür', (tester) async {
    await pumpMenu(tester, items: const []);
    expect(find.text('Menü henüz boş'), findsOneWidget);
  });
}
