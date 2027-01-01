// P11 – Kullanıcı satırı
import 'package:borsalig_mobile/models/admin_user.dart';
import 'package:borsalig_mobile/widgets/status_badge.dart';
import 'package:flutter/material.dart';

/// Ad ve e-posta, sağda rol. Pasif hesap rozetle ayrılır (FR-USR-01).
class UserRow extends StatelessWidget {
  const UserRow({super.key, required this.user, required this.onTap});

  /// Uzun rol adı büyük yazıda alt satıra geçer, ada yer kalır.
  static const _roleMaxWidth = 150.0;

  final AdminUser user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Ekran okuyucu satırı tek cümle okur.
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.displayName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    Text(
                      user.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _roleMaxWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 4,
                  children: [
                    Text(
                      user.roleLabel,
                      textAlign: TextAlign.end,
                      style: theme.textTheme.bodyMedium,
                    ),
                    if (!user.isActive)
                      const StatusBadge(label: 'Pasif', tone: .gray),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
