// P04 – Alt menülü çerçeve, P05 – Piyasalar sekmesi, P06 – Portföy sekmesi,
// P07 – Ligler sekmesi
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/providers/permission_providers.dart';
import 'package:borsalig_mobile/providers/settings_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ShellTab {
  const ShellTab({
    required this.label,
    required this.icon,
    this.anyOf = const {},
  });

  final String label;
  final IconData icon;

  /// Kodlardan biri yeter. Boşsa herkes görür.
  final Set<String> anyOf;
}

/// Alt menünün öğeleri. Sıra ve sayı router'daki dallarla aynıdır; ekranı
/// yazılmamış sekme eklenmez.
const shellTabs = [
  ShellTab(label: 'Ana sayfa', icon: Icons.home_outlined),
  ShellTab(label: 'Piyasalar', icon: Icons.show_chart),
  ShellTab(
    label: 'Portföy',
    icon: Icons.work_outline,
    anyOf: {Permissions.portfolioRead},
  ),
  ShellTab(
    label: 'Ligler',
    icon: Icons.emoji_events_outlined,
    anyOf: {Permissions.leagueRead},
  ),
  ShellTab(label: 'Menü', icon: Icons.menu),
];

/// Ana sekmelerin çevresi: dar ekranda alt menü, 600 dp ve üstünde yan menü.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell, this.tabs = shellTabs});

  final StatefulNavigationShell shell;
  final List<ShellTab> tabs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owned = ref.watch(permissionsProvider);
    final developerMode = ref.watch(developerModeProvider);
    // Görünen sekmelerin dal numaraları. Gizli sekme sırayı kaydırır.
    final branches = [
      for (final (index, tab) in tabs.indexed)
        if (developerMode || Permissions.matches(tab.anyOf, owned)) index,
    ];
    final visibleTabs = [for (final index in branches) tabs[index]];
    // Açık sekmenin yetkisi kalktıysa router Ana sayfa'yı açana kadar -1 olur.
    final current = branches.indexOf(shell.currentIndex);
    final selected = current < 0 ? 0 : current;
    void select(int index) => shell.goBranch(
      branches[index],
      // Açık sekmeye yeniden dokununca o sekmenin ilk sayfasına dönülür.
      initialLocation: index == current,
    );

    final isWide = MediaQuery.sizeOf(context).width >= 600;
    return PopScope(
      // Geri tuşu diğer sekmelerde önce Ana sayfa'ya gider, oradan çıkar.
      canPop: shell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shell.goBranch(0);
      },
      child: Scaffold(
        body: isWide
            ? Row(
                children: [
                  _SideMenu(
                    tabs: visibleTabs,
                    selected: selected,
                    onSelect: select,
                  ),
                  const VerticalDivider(),
                  Expanded(child: shell),
                ],
              )
            : shell,
        bottomNavigationBar: isWide
            ? null
            : _BottomMenu(
                tabs: visibleTabs,
                selected: selected,
                onSelect: select,
              ),
      ),
    );
  }
}

class _BottomMenu extends StatelessWidget {
  const _BottomMenu({
    required this.tabs,
    required this.selected,
    required this.onSelect,
  });

  final List<ShellTab> tabs;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Stack(
        children: [
          NavigationBar(
            selectedIndex: selected,
            onDestinationSelected: onSelect,
            destinations: [
              for (final tab in tabs)
                NavigationDestination(icon: Icon(tab.icon), label: tab.label),
            ],
          ),
          // Seçili sekmenin üstündeki çizgi: sekme genişliğinde, 3 dp.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 3,
            child: Align(
              alignment: Alignment(selected * 2 / (tabs.length - 1) - 1, 0),
              child: FractionallySizedBox(
                widthFactor: 1 / tabs.length,
                child: ColoredBox(
                  color: scheme.primary,
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SideMenu extends StatelessWidget {
  const _SideMenu({
    required this.tabs,
    required this.selected,
    required this.onSelect,
  });

  final List<ShellTab> tabs;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Yatay telefonda yükseklik azdır, etiketler yazılmaz.
    final isShort = MediaQuery.sizeOf(context).height < 480;
    return NavigationRail(
      backgroundColor: scheme.surface,
      minWidth: 80,
      scrollable: true,
      useIndicator: false,
      labelType: isShort
          ? NavigationRailLabelType.none
          : NavigationRailLabelType.all,
      selectedIconTheme: IconThemeData(size: 24, color: scheme.primary),
      unselectedIconTheme: IconThemeData(
        size: 24,
        color: scheme.onSurfaceVariant,
      ),
      selectedLabelTextStyle: theme.textTheme.labelSmall!.copyWith(
        color: scheme.primary,
        fontWeight: FontWeight.w700,
      ),
      unselectedLabelTextStyle: theme.textTheme.labelSmall!.copyWith(
        color: scheme.onSurfaceVariant,
      ),
      selectedIndex: selected,
      onDestinationSelected: onSelect,
      destinations: [
        for (final tab in tabs)
          NavigationRailDestination(
            icon: Icon(tab.icon),
            label: Text(tab.label),
            // Etiketsiz öğe 36 dp kalıyor, dokunma alanı en az 48 olmalı.
            padding: isShort ? const EdgeInsets.symmetric(vertical: 8) : null,
          ),
      ],
    );
  }
}
