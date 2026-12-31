// P07 – Lig detayının "Bilgi" sekmesi
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/models/league.dart';
import 'package:borsalig_mobile/providers/permission_providers.dart';
import 'package:borsalig_mobile/providers/portfolio_providers.dart';
import 'package:borsalig_mobile/widgets/info_row.dart';
import 'package:borsalig_mobile/widgets/league_members_section.dart';
import 'package:borsalig_mobile/widgets/permission_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Davet kodu, ligin bilgileri, üyeler ve ayrılma (FR-LGE-11).
class LeagueInfoTab extends StatelessWidget {
  const LeagueInfoTab({
    super.key,
    required this.league,
    required this.onRemove,
    required this.onLeave,
  });

  final League league;

  /// İstek sürerken ikisi de null, butonlar kilitlenir.
  final ValueChanged<LeagueMember>? onRemove;
  final VoidCallback? onLeave;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Başlamamış ligde ilk iş arkadaş çağırmaktır, kod en üsttedir.
        if (league.isPending) InviteCodeBox(league: league),
        InfoRow(label: 'Başlangıç', value: Formatters.dateTime(league.startAt)),
        InfoRow(label: 'Bitiş', value: Formatters.dateTime(league.endAt)),
        InfoRow(
          label: 'Başlangıç bakiyesi',
          value: Formatters.money(league.startingBalance),
        ),
        InfoRow(
          label: 'İzinli piyasalar',
          value: [for (final market in league.markets) market.code].join(', '),
        ),
        InfoRow(label: 'Kurucu', value: league.ownerName),
        _MyPortfolioLink(leagueId: league.id),
        LeagueMembersSection(
          league: league,
          showInviteCode: !league.isPending,
          onRemove: onRemove,
        ),
        if (league.canManage)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Text(
              'Ligden ayrılmak için ligi silmelisin',
              style: theme.textTheme.bodySmall!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        if (league.canLeave)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: PermissionGate(
              permission: Permissions.leagueJoin,
              child: DangerButton(label: 'Ligden ayrıl', onPressed: onLeave),
            ),
          ),
        const SizedBox(height: 20),
      ],
    );
  }
}

/// Kullanıcının bu ligdeki portföyünü 8 Portföy'de açar. Portföyü yoksa
/// çizilmez, ayrıldığı ligde vardır (FR-LGE-23).
class _MyPortfolioLink extends ConsumerWidget {
  const _MyPortfolioLink({required this.leagueId});

  final int leagueId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Yetki yoksa portföy provider'ına hiç dokunulmaz, istek atılmaz.
    final canRead = ref
        .watch(permissionsProvider)
        .contains(Permissions.portfolioRead);
    if (!canRead) return const SizedBox.shrink();
    final portfolio = (ref.watch(portfoliosProvider).value ?? const [])
        .where((item) => item.leagueId == leagueId)
        .firstOrNull;
    if (portfolio == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: () {
        ref.read(selectedPortfolioIdProvider.notifier).select(portfolio.id);
        context.go(Routes.portfolio);
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text('Portföyüm', style: theme.textTheme.titleSmall),
            ),
            Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

/// Geri alınamayan işlemin kırmızı çerçeveli butonu. [onPressed] null ise
/// kilitlidir.
class DangerButton extends StatelessWidget {
  const DangerButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: scheme.error,
        side: BorderSide(
          color: onPressed == null ? scheme.outlineVariant : scheme.error,
          width: 2,
        ),
      ),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}
