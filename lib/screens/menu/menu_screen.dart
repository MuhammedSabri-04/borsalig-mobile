// P04 – Menü sayfası
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/providers/permission_providers.dart';
import 'package:borsalig_mobile/providers/settings_providers.dart';
import 'package:borsalig_mobile/screens/menu/menu_items.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/empty_state.dart';
import 'package:borsalig_mobile/widgets/permission_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class MenuScreen extends ConsumerWidget {
  const MenuScreen({super.key, this.items = menuItems});

  final List<MenuItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final owned = ref.watch(permissionsProvider);
    final sections = visibleSections(
      items,
      owned,
      developerMode: ref.watch(developerModeProvider),
    );
    return Scaffold(
      appBar: AppTopBar(
        title: 'Menü',
        subtitle: user == null
            ? null
            : '${user.displayName} · ${user.roleLabel}',
      ),
      body: sections.isEmpty
          ? EmptyState(
              title: 'Menü henüz boş',
              message: 'Yeni sayfalar eklendikçe burada görünür.',
            )
          : ListView(
              children: [
                for (final MapEntry(key: section, value: items)
                    in sections.entries) ...[
                  _SectionTitle(section.label),
                  for (final item in items)
                    _MenuRow(
                      item: item,
                      allowed: Permissions.matches(item.anyOf, owned),
                    ),
                ],
              ],
            ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Semantics(
        header: true,
        child: Text(
          label,
          style: theme.textTheme.titleSmall!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.item, required this.allowed});

  final MenuItem item;

  /// Yetki yoksa satır sadece geliştirici modunda ve işaretli görünür.
  final bool allowed;

  @override
  Widget build(BuildContext context) {
    final label = Text(item.label);
    return ListTile(
      minTileHeight: 56,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      leading: Icon(item.icon),
      title: allowed
          ? label
          : Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [label, const DeveloperTag()],
            ),
      trailing: const Icon(Icons.chevron_right, size: 18),
      onTap: () => context.push(item.route),
    );
  }
}
