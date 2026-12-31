// P07 – Ligler ekranı
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/providers/league_providers.dart';
import 'package:borsalig_mobile/providers/permission_providers.dart';
import 'package:borsalig_mobile/providers/settings_providers.dart';
import 'package:borsalig_mobile/screens/leagues/league_row.dart';
import 'package:borsalig_mobile/widgets/action_bar.dart';
import 'package:borsalig_mobile/widgets/app_tabs.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/empty_state.dart';
import 'package:borsalig_mobile/widgets/paged_list_view.dart';
import 'package:borsalig_mobile/widgets/permission_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Kullanıcının ligleri ve bütün ligler (FR-LGE-10).
class LeaguesScreen extends ConsumerStatefulWidget {
  const LeaguesScreen({super.key});

  @override
  ConsumerState<LeaguesScreen> createState() => _LeaguesScreenState();
}

class _LeaguesScreenState extends ConsumerState<LeaguesScreen> {
  /// Bundan alçak pencerede (yatay telefon) butonlar listenin üstünde ve
  /// onunla birlikte kayar, yoksa satırlara yer kalmazdı.
  static const _pinnedActionsMinHeight = 480.0;

  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    // Lige katılamayan kullanıcının ligi de olmaz (M8).
    final canJoin = ref
        .watch(permissionsProvider)
        .contains(Permissions.leagueJoin);
    final scope = canJoin && _tab == 0 ? LeagueScope.mine : LeagueScope.all;
    final list = leaguesProvider(scope);
    final notifier = ref.watch(list.notifier);
    final actions = _actions();
    final isPinned =
        MediaQuery.sizeOf(context).height >= _pinnedActionsMinHeight;
    return Scaffold(
      appBar: AppTopBar(
        title: 'Ligler',
        bottom: canJoin
            ? PreferredSize(
                preferredSize: const Size.fromHeight(52),
                child: AppTabs(
                  labels: const ['Liglerim', 'Tüm ligler'],
                  selected: _tab,
                  onBand: true,
                  onChanged: (index) => setState(() => _tab = index),
                ),
              )
            : null,
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: PagedListView(
                // Sekme değişince liste baştan başlar.
                key: ValueKey(scope),
                value: ref.watch(list),
                header: actions == null || isPinned
                    ? null
                    : Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                        child: actions,
                      ),
                itemBuilder: (context, league) => LeagueRow(
                  league: league,
                  onTap: () => context.go(Routes.league(league.id)),
                ),
                onLoadMore: notifier.loadMore,
                onRefresh: notifier.reload,
                onRetry: () => ref.invalidate(list),
                refreshMessage: 'Ligler yenileniyor',
                staleMessage: 'Ligler güncellenemiyor',
                empty: switch (scope) {
                  .mine => EmptyState(
                    title: 'Henüz bir lige üye değilsin',
                    message: 'Lig kur veya davet koduyla katıl',
                  ),
                  .all => EmptyState(title: 'Henüz lig yok'),
                },
              ),
            ),
            if (actions != null && isPinned) ActionBar(child: actions),
          ],
        ),
      ),
    );
  }

  /// Görünen butonlar: iki, bir (tam genişlik) veya hiç.
  Widget? _actions() {
    final owned = ref.watch(permissionsProvider);
    final developerMode = ref.watch(developerModeProvider);
    bool isVisible(String code) =>
        developerMode || Permissions.matches({code}, owned);
    final buttons = [
      if (isVisible(Permissions.leagueJoin))
        PermissionGate(
          permission: Permissions.leagueJoin,
          child: OutlinedButton(
            onPressed: () => context.push(Routes.joinLeague),
            child: const Text('Koduyla katıl'),
          ),
        ),
      if (isVisible(Permissions.leagueCreate))
        PermissionGate(
          permission: Permissions.leagueCreate,
          child: FilledButton(
            onPressed: () => context.push(Routes.newLeague),
            child: const Text('Lig oluştur'),
          ),
        ),
    ];
    return switch (buttons) {
      [final first, final second] => ButtonPair(first: first, second: second),
      [final only] => SizedBox(width: double.infinity, child: only),
      _ => null,
    };
  }
}
