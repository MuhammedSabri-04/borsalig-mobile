// P07 – Lig detayı ekranı
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/league.dart';
import 'package:borsalig_mobile/models/league_detail.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/providers/league_providers.dart';
import 'package:borsalig_mobile/screens/leagues/league_dialogs.dart';
import 'package:borsalig_mobile/screens/leagues/league_info_tab.dart';
import 'package:borsalig_mobile/screens/leagues/league_ranking_tab.dart';
import 'package:borsalig_mobile/widgets/action_bar.dart';
import 'package:borsalig_mobile/widgets/app_tabs.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/permission_gate.dart';
import 'package:borsalig_mobile/widgets/refresh_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Ligin sıralaması ve bilgileri (FR-LGE-11…16).
class LeagueDetailScreen extends ConsumerStatefulWidget {
  const LeagueDetailScreen({super.key, required this.id});

  final int id;

  @override
  ConsumerState<LeagueDetailScreen> createState() => _LeagueDetailScreenState();
}

class _LeagueDetailScreenState extends ConsumerState<LeagueDetailScreen> {
  static const _infoTab = 1;

  /// Bundan alçak gövdede (yatay telefon) alt çubuk içerikle birlikte kayar.
  static const _pinnedActionsMinHeight = 400.0;

  /// İlk veri gelince bir kez belirlenir. Lig ekran açıkken başlarsa
  /// kullanıcının baktığı sekme değişmez.
  int? _tab;
  bool _refreshing = false;

  /// Silme, ayrılma veya üye çıkarma isteği sürüyor.
  bool _busy = false;

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    try {
      await ref.read(leagueDetailProvider(widget.id).notifier).refresh();
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  /// Lig silinmiş: okunacak bir şey kalmadı, listeye dönülür.
  void _leaveIfMissing(AsyncValue<LeagueDetail> value) {
    if (value case AsyncError(error: ApiException(status: 404, :final message))
        when mounted) {
      ref.read(messageProvider.notifier).show(message);
      context.go(Routes.leagues);
    }
  }

  void _setBusy(bool busy) {
    if (mounted) setState(() => _busy = busy);
  }

  Future<void> _delete(League league) async {
    final isDeleted = await confirmDeleteLeague(
      context,
      ref,
      league: league,
      onBusy: _setBusy,
    );
    if (isDeleted && mounted) context.go(Routes.leagues);
  }

  Future<void> _leave(League league) async {
    final hasLeft = await confirmLeaveLeague(
      context,
      ref,
      league: league,
      onBusy: _setBusy,
    );
    // Süren ligden ayrılan ligi izlemeye devam eder.
    if (hasLeft && league.isPending && mounted) context.go(Routes.leagues);
  }

  @override
  Widget build(BuildContext context) {
    final provider = leagueDetailProvider(widget.id);
    ref.listen(provider, (_, value) => _leaveIfMissing(value));
    final value = ref.watch(provider);
    final league = value.value?.league;
    if (league != null) _tab ??= league.isPending ? _infoTab : 0;
    return Scaffold(
      appBar: AppTopBar(
        title: league?.name ?? 'Lig',
        subtitle: league == null
            ? null
            : [league.statusLabel, if (league.hasLeft) 'Ayrıldın'].join(' · '),
        showBack: true,
        bottom: league == null
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(52),
                child: AppTabs(
                  labels: const ['Sıralama', 'Bilgi'],
                  selected: _tab!,
                  onBand: true,
                  onChanged: (index) => setState(() => _tab = index),
                ),
              ),
      ),
      body: SafeArea(
        top: false,
        child: value.when(
          // Eldeki veri, yenilenirken veya yenileme hata alınca kalır.
          skipLoadingOnReload: true,
          skipLoadingOnRefresh: value.hasValue,
          skipError: true,
          loading: () => const LoadingView(skeleton: 8),
          error: (error, _) =>
              ErrorView(error: error, onRetry: () => ref.invalidate(provider)),
          data: (detail) => _content(
            detail,
            myId: ref.watch(currentUserProvider)?.id,
            isStale: value.hasError,
          ),
        ),
      ),
    );
  }

  Widget _content(
    LeagueDetail detail, {
    required int? myId,
    required bool isStale,
  }) {
    final league = detail.league;
    final actions = league.canManage
        ? PermissionGate(
            permission: Permissions.leagueCreate,
            child: ActionBar(
              child: ButtonPair(
                first: DangerButton(
                  label: 'Ligi sil',
                  onPressed: _busy ? null : () => _delete(league),
                ),
                second: FilledButton(
                  onPressed: _busy
                      ? null
                      : () => context.push(Routes.editLeague(league.id)),
                  child: const Text('Düzenle'),
                ),
              ),
            ),
          )
        : null;
    return LayoutBuilder(
      builder: (context, constraints) {
        final isPinned = constraints.maxHeight >= _pinnedActionsMinHeight;
        return Column(
          children: [
            if (_refreshing)
              const RefreshBar(message: 'Lig yenileniyor')
            else if (isStale)
              const StaleBar(message: 'Sıralama güncellenemiyor'),
            Expanded(
              // Flutter'ın yuvarlak göstergesi yerine kendi şeridimiz (M33).
              child: RefreshIndicator.noSpinner(
                onRefresh: _refresh,
                child: CustomScrollView(
                  // Sekme değişince içerik baştan başlar.
                  key: ValueKey(_tab),
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    if (_tab == _infoTab)
                      SliverToBoxAdapter(
                        child: LeagueInfoTab(
                          league: league,
                          onRemove: _busy
                              ? null
                              : (member) => confirmRemoveMember(
                                  this.context,
                                  ref,
                                  league: league,
                                  member: member,
                                  onBusy: _setBusy,
                                ),
                          onLeave: _busy ? null : () => _leave(league),
                        ),
                      )
                    else
                      LeagueRankingTab(detail: detail, myId: myId),
                    if (actions != null && !isPinned)
                      SliverToBoxAdapter(child: actions),
                  ],
                ),
              ),
            ),
            if (actions != null && isPinned) actions,
          ],
        );
      },
    );
  }
}
