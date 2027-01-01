// P10 – Ana sayfa: diğer ligler ve son ligler
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/home_leagues.dart';
import 'package:borsalig_mobile/providers/home_providers.dart';
import 'package:borsalig_mobile/screens/dashboard/home_section.dart';
import 'package:borsalig_mobile/screens/leagues/league_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Lig sırasında görünen ligden sonrakiler: her birinde kullanıcının sırası.
/// Devam eden lig yoksa bunu söyler.
class OtherLeaguesSection extends StatelessWidget {
  const OtherLeaguesSection({super.key, required this.leagues});

  /// Devam eden bütün ligler, ilki dahil.
  final List<HomeLeague> leagues;

  @override
  Widget build(BuildContext context) {
    final others = leagues.skip(1).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeSectionHeader(
          title: switch (others.length) {
            0 => 'Liglerin',
            1 => 'Diğer ligin',
            _ => 'Diğer liglerin',
          },
          link: HomeLink('Liglere git', () => context.go(Routes.leagues)),
        ),
        if (others.isEmpty)
          const HomeNote('Devam eden ligin yok.')
        else
          for (final item in others) _OtherLeagueRow(item),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _OtherLeagueRow extends StatelessWidget {
  const _OtherLeagueRow(this.item);

  final HomeLeague item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Ekran okuyucu satırı tek cümle okur.
    return MergeSemantics(
      child: InkWell(
        onTap: () => context.go(Routes.league(item.league.id)),
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(item.league.name, style: theme.textTheme.titleLarge),
              Text(
                '${item.league.memberCount} kişide ${item.me.rank}. sıradasın',
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lige katılamayan kullanıcıya en yeni ligler (FR-LGE-10).
class RecentLeaguesSection extends ConsumerWidget {
  const RecentLeaguesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => HomeSection(
    title: 'Son ligler',
    link: HomeLink('Liglere git', () => context.go(Routes.leagues)),
    value: ref.watch(homeLeaguesProvider),
    onRetry: () => ref.invalidate(homeLeaguesProvider),
    builder: (leagues) => leagues.recent.isEmpty
        ? const HomeNote('Henüz lig yok')
        : Column(
            children: [
              for (final league in leagues.recent)
                LeagueRow(
                  league: league,
                  onTap: () => context.go(Routes.league(league.id)),
                ),
            ],
          ),
  );
}
