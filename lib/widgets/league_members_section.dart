// P07 – Davet kodu ve lig üyeleri
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/models/league.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/widgets/permission_gate.dart';
import 'package:borsalig_mobile/widgets/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Lig formunun ve lig detayının ortak bölümü (M38).
class LeagueMembersSection extends StatelessWidget {
  const LeagueMembersSection({
    super.key,
    required this.league,
    required this.onRemove,
    this.showInviteCode = true,
  });

  final League league;

  /// "Çıkar". İstek sürerken null, butonlar kilitlenir.
  final ValueChanged<LeagueMember>? onRemove;

  /// Kod başka yerde çizildiyse kapatılır.
  final bool showInviteCode;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (showInviteCode) InviteCodeBox(league: league),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        child: Semantics(
          header: true,
          child: Text(
            'Üyeler (${league.memberCount})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ),
      for (final member in league.members)
        _MemberRow(
          member: member,
          canRemove: league.canManage && !member.isOwner,
          onRemove: onRemove,
        ),
    ],
  );
}

/// Davet kodu ve "Kopyala". Kod sadece ligden ayrılmamış üyeye gelir, yoksa
/// hiç çizilmez (FR-LGE-11).
class InviteCodeBox extends ConsumerWidget {
  const InviteCodeBox({super.key, required this.league});

  final League league;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final code = league.inviteCode;
    if (code == null) return const SizedBox.shrink();
    final styles = Theme.of(context).textTheme;
    return Container(
      color: AppColors.of(context).surfaceSoft,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Davet kodu', style: styles.bodyMedium),
                  // Büyük yazıda kod bölünmez, sığana kadar küçülür.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(code, style: styles.displaySmall),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton(
            onPressed: () async {
              final messages = ref.read(messageProvider.notifier);
              // Clipboard: cihazın ortak panosu.
              await Clipboard.setData(ClipboardData(text: code));
              messages.show('Kod kopyalandı');
            },
            child: const Text('Kopyala'),
          ),
        ],
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.member,
    required this.canRemove,
    required this.onRemove,
  });

  final LeagueMember member;
  final bool canRemove;
  final ValueChanged<LeagueMember>? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final onRemove = this.onRemove;
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(member.displayName, style: theme.textTheme.bodyLarge),
          ),
          const SizedBox(width: 12),
          if (member.isOwner) StatusBadge(label: member.roleLabel, tone: .gray),
          if (canRemove)
            PermissionGate(
              permission: Permissions.leagueCreate,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  foregroundColor: scheme.error,
                  side: BorderSide(
                    color: onRemove == null
                        ? scheme.outlineVariant
                        : scheme.error,
                    width: 2,
                  ),
                ),
                onPressed: onRemove == null ? null : () => onRemove(member),
                child: Text(
                  'Çıkar',
                  // Her satırda aynı buton var, ekran okuyucu kimi söyler.
                  semanticsLabel: '${member.displayName}, çıkar',
                ),
              ),
            ),
        ],
      ),
    );
  }
}
