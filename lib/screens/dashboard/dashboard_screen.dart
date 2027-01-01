// P04 – Ana sayfa, ilk hâli, P08 – alarm kısayolu, P10 – tam hâli
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/models/home_leagues.dart';
import 'package:borsalig_mobile/providers/announcement_providers.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/providers/home_providers.dart';
import 'package:borsalig_mobile/providers/market_providers.dart';
import 'package:borsalig_mobile/providers/periodic_refresh.dart';
import 'package:borsalig_mobile/providers/permission_providers.dart';
import 'package:borsalig_mobile/providers/portfolio_providers.dart';
import 'package:borsalig_mobile/providers/report_providers.dart';
import 'package:borsalig_mobile/providers/settings_providers.dart';
import 'package:borsalig_mobile/providers/watchlist_providers.dart';
import 'package:borsalig_mobile/providers/welcome_provider.dart';
import 'package:borsalig_mobile/screens/dashboard/announcements_section.dart';
import 'package:borsalig_mobile/screens/dashboard/home_section.dart';
import 'package:borsalig_mobile/screens/dashboard/league_rank_section.dart';
import 'package:borsalig_mobile/screens/dashboard/leagues_section.dart';
import 'package:borsalig_mobile/screens/dashboard/management_section.dart';
import 'package:borsalig_mobile/screens/dashboard/markets_section.dart';
import 'package:borsalig_mobile/screens/dashboard/portfolio_section.dart';
import 'package:borsalig_mobile/screens/dashboard/today_section.dart';
import 'package:borsalig_mobile/screens/dashboard/watchlist_section.dart';
import 'package:borsalig_mobile/screens/menu/menu_items.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/refresh_bar.dart';
import 'package:borsalig_mobile/widgets/top_bar_shortcuts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ana sayfa. Tek sayfadır, her bölüm kendi yetki koduna bağlıdır (M6): kodu
/// olmayanın bölümü çizilmez ve verisi istenmez.
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key, this.menu = menuItems});

  /// Yönetim kısayollarının alındığı menü.
  final List<MenuItem> menu;

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  bool _refreshing = false;

  /// Görünen bölümlerin hepsini yeniden okur.
  Future<void> _refresh(Set<String> owned, int? personalId) async {
    setState(() => _refreshing = true);
    try {
      await Future.wait([
        if (owned.contains(Permissions.reportRead)) _reload(reportProvider),
        if (owned.contains(Permissions.leagueRead))
          _reload(homeLeaguesProvider),
        if (owned.contains(Permissions.portfolioRead)) ...[
          _reload(portfoliosProvider),
          if (personalId != null) _reload(portfolioProvider(personalId)),
        ],
        if (owned.contains(Permissions.watchlistManage))
          _reload(watchlistsProvider),
        _reload(marketsProvider),
        _reload(latestAnnouncementsProvider),
      ]);
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  /// `refresh()` değeri olmayan veriyi okumaz. İlk okuması başarısız olan
  /// baştan okunur, süren ilk okumanın bitmesi beklenir.
  Future<void> _reload<N extends PeriodicRefresh<T>, T>(
    AsyncNotifierProvider<N, T> provider,
  ) async {
    final value = ref.read(provider);
    if (value.hasValue) return ref.read(provider.notifier).refresh();
    if (!value.isLoading) ref.invalidate(provider);
    try {
      await ref.read(provider.future);
    } catch (_) {
      // Hatayı bölümün kendisi gösterir.
    }
  }

  /// Son yenilemesi hata almış, eski verisi duran bölüm var mı?
  bool _isStale<N extends AsyncNotifier<T>, T>(
    AsyncNotifierProvider<N, T> provider,
  ) => ref.watch(provider.select((v) => v.hasValue && v.hasError));

  @override
  Widget build(BuildContext context) {
    if (ref.watch(currentUserProvider.select((user) => user == null))) {
      // Çıkışta ekran kapanana kadar bir an kullanıcısız çizilir.
      return const Scaffold(appBar: AppTopBar(title: 'Ana sayfa'));
    }
    final owned = ref.watch(permissionsProvider);
    final hasReport = owned.contains(Permissions.reportRead);
    final hasLeagues = owned.contains(Permissions.leagueRead);
    final hasOwnLeagues = hasLeagues && owned.contains(Permissions.leagueJoin);
    final hasPortfolio = owned.contains(Permissions.portfolioRead);
    final hasWatchlist = owned.contains(Permissions.watchlistManage);
    final shortcuts =
        visibleSections(
          widget.menu,
          owned,
          developerMode: ref.watch(developerModeProvider),
        )[MenuSection.management] ??
        const [];
    // Tek etkisi Piyasalar'ın yeridir, rol adına bakılmaz.
    final isManager = hasReport || shortcuts.isNotEmpty;

    final leagues = hasOwnLeagues ? ref.watch(homeLeaguesProvider) : null;
    final active = leagues?.value?.active;
    final first = active?.firstOrNull;
    final portfolios = hasPortfolio
        ? ref.watch(portfoliosProvider).value
        : null;
    final personalId = portfolios
        ?.where((item) => item.isPersonal)
        .firstOrNull
        ?.id;
    final isStale = [
      if (hasReport) _isStale(reportProvider),
      if (hasLeagues) _isStale(homeLeaguesProvider),
      if (hasPortfolio) _isStale(portfoliosProvider),
      if (personalId != null) _isStale(portfolioProvider(personalId)),
      if (hasWatchlist) _isStale(watchlistsProvider),
      _isStale(marketsProvider),
      _isStale(latestAnnouncementsProvider),
    ].contains(true);

    final title = first != null
        ? first.league.name
        : isManager && !hasPortfolio
        ? 'Bugün'
        : 'Ana sayfa';
    return Scaffold(
      appBar: AppTopBar(
        title: title,
        subtitle: first == null
            ? null
            : 'Bitiş ${Formatters.date(first.league.endAt)}, '
                  '${first.league.memberCount} üye',
        actions: const [AlertsShortcut()],
      ),
      body: Column(
        children: [
          if (_refreshing)
            const RefreshBar(message: 'Ana sayfa yenileniyor')
          else if (isStale)
            const StaleBar(message: 'Bazı bilgiler güncellenemiyor'),
          Expanded(
            // Flutter'ın yuvarlak göstergesi yerine kendi şeridimiz (M33).
            child: RefreshIndicator.noSpinner(
              onRefresh: () => _refresh(owned, personalId),
              // `ListView` değil: ekran dışına kayan bölüm silinmez, verisi
              // kalır ve geri kayınca yeniden istenmez.
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: _Sections(
                  children: [
                    if (hasReport) TodaySection(showTitle: title != 'Bugün'),
                    if (isManager) const MarketsSection(),
                    if (shortcuts.isNotEmpty)
                      ManagementSection(items: shortcuts, owned: owned),
                    if (leagues != null && active == null)
                      // Okunana kadar lig bölümlerinin yerinde tek bölüm durur.
                      HomeSection<HomeLeagues>(
                        title: 'Liglerin',
                        value: leagues,
                        onRetry: () => ref.invalidate(homeLeaguesProvider),
                        builder: (_) => const SizedBox.shrink(),
                      ),
                    if (first != null)
                      LeagueRankSection(
                        item: first,
                        ownRowKey: ref.watch(welcomeAnchorsProvider).rankRow,
                      ),
                    // Liste okunduysa ve kişisel portföy yoksa bölüm de yoktur.
                    if (hasPortfolio &&
                        (portfolios == null || personalId != null))
                      PortfolioSection(personalId: personalId),
                    if (hasWatchlist) const WatchlistSection(),
                    if (active != null && active.length != 1)
                      OtherLeaguesSection(leagues: active),
                    if (hasLeagues && !hasOwnLeagues)
                      const RecentLeaguesSection(),
                    if (!isManager) const MarketsSection(),
                    const AnnouncementsSection(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bölümler alt alta, aralarında soluk bant. Petrol bandın devamı olan
/// bölümden sonra soluk bant gerekmez, zeminin rengi zaten ayırır.
class _Sections extends StatelessWidget {
  const _Sections({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, child) in children.indexed)
        // Anahtar sayesinde üstüne yeni bölüm gelen bölüm yeniden kurulmaz,
        // verisini dinlemeye ara vermez.
        Column(
          key: ValueKey(child.runtimeType),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: index == 0 || _isBand(children[index - 1]) ? 0 : 12,
              color: AppColors.of(context).surfaceSoft,
            ),
            child,
          ],
        ),
    ],
  );

  static bool _isBand(Widget section) =>
      section is TodaySection || section is LeagueRankSection;
}
