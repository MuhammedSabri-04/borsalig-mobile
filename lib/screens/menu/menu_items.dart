// P04 – Menü öğeleri, P06 – Emirlerim, P08 – izleme listeleri ve alarmlar,
// P10 – Profil ve Ayarlar, P11 – Kullanıcılar,
// P12 – Roller ve yetkiler, P13 – Piyasa yönetimi, P14 – Raporlar
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/screens/management/management_tab.dart';
import 'package:flutter/material.dart';

enum MenuSection {
  operations('İşlemler'),
  management('Yönetim'),
  account('Hesap');

  const MenuSection(this.label);

  final String label;
}

class MenuItem {
  const MenuItem({
    required this.section,
    required this.label,
    required this.icon,
    required this.route,
    this.anyOf = const {},
  });

  final MenuSection section;
  final String label;
  final IconData icon;
  final String route;

  /// Kodlardan biri yeter. Boşsa herkes görür.
  final Set<String> anyOf;
}

/// Menü'nün öğeleri (06 bölüm 6). Her öğe kendi ekranıyla birlikte eklenir.
const menuItems = [
  MenuItem(
    section: MenuSection.operations,
    label: 'Emirlerim',
    icon: Icons.receipt_long_outlined,
    route: Routes.orders,
    anyOf: {Permissions.portfolioRead},
  ),
  MenuItem(
    section: MenuSection.operations,
    label: 'Takip ettiklerim',
    icon: Icons.star_outline,
    route: Routes.watchlists,
    anyOf: {Permissions.watchlistManage},
  ),
  MenuItem(
    section: MenuSection.operations,
    label: 'Fiyat alarmları',
    icon: Icons.alarm,
    route: Routes.alerts,
    anyOf: {Permissions.alertManage},
  ),
  MenuItem(
    section: MenuSection.management,
    label: 'Kullanıcılar',
    icon: Icons.group_outlined,
    route: Routes.users,
    anyOf: {Permissions.userRead},
  ),
  MenuItem(
    section: MenuSection.management,
    label: 'Roller ve yetkiler',
    icon: Icons.admin_panel_settings_outlined,
    route: Routes.roles,
    anyOf: {Permissions.roleManage},
  ),
  MenuItem(
    section: MenuSection.management,
    label: 'Piyasa yönetimi',
    icon: Icons.tune,
    route: Routes.marketManagement,
    anyOf: ManagementTab.pageCodes,
  ),
  MenuItem(
    section: MenuSection.management,
    label: 'Raporlar',
    icon: Icons.bar_chart_outlined,
    route: Routes.reports,
    anyOf: {Permissions.reportRead},
  ),
  MenuItem(
    section: MenuSection.account,
    label: 'Profil',
    icon: Icons.person_outline,
    route: Routes.profile,
  ),
  MenuItem(
    section: MenuSection.account,
    label: 'Ayarlar',
    icon: Icons.settings_outlined,
    route: Routes.settings,
  ),
];

/// Kullanıcının göreceği bölümler ve öğeleri. Öğesi kalmayan bölüm dönmez.
Map<MenuSection, List<MenuItem>> visibleSections(
  List<MenuItem> items,
  Set<String> owned, {
  required bool developerMode,
}) {
  final visible = items.where(
    (item) => developerMode || Permissions.matches(item.anyOf, owned),
  );
  return {
    for (final section in MenuSection.values)
      if (visible.any((item) => item.section == section))
        section: [...visible.where((item) => item.section == section)],
  };
}
