// P10 – Ana sayfa: yönetim kısayolları
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/screens/menu/menu_items.dart';
import 'package:borsalig_mobile/widgets/permission_gate.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Menü'nün Yönetim bölümündeki öğeler, çerçeveli ve iki sütun. Ayrı liste
/// tutulmaz: yeni yönetim ekranı Menü'ye eklenince burada da görünür.
class ManagementSection extends StatelessWidget {
  const ManagementSection({
    super.key,
    required this.items,
    required this.owned,
  });

  static const _gap = 10.0;

  /// İki sütun için bir kısayola gereken en az genişlik. Yazı büyüyünce artar.
  static const _minWidth = 150.0;

  final List<MenuItem> items;
  final Set<String> owned;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final needed = MediaQuery.textScalerOf(context).scale(_minWidth);
        final columns = constraints.maxWidth >= 2 * needed + _gap ? 2 : 1;
        return Column(
          spacing: _gap,
          children: [
            for (var i = 0; i < items.length; i += columns)
              // Aynı satırdaki iki kısayol eşit yüksekliktedir.
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _gap,
                  children: [
                    for (final item in items.skip(i).take(columns))
                      Expanded(child: _shortcut(item)),
                    if (i + columns > items.length) const Spacer(),
                  ],
                ),
              ),
          ],
        );
      },
    ),
  );

  Widget _shortcut(MenuItem item) {
    final shortcut = _Shortcut(item);
    return Permissions.matches(item.anyOf, owned)
        ? shortcut
        : DeveloperBadge(child: shortcut);
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut(this.item);

  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          color: theme.colorScheme.surface,
          shape: RoundedRectangleBorder(
            side: BorderSide(
              color: AppColors.of(context).choiceLine,
              width: 1.5,
            ),
            borderRadius: const BorderRadius.all(Radius.circular(4)),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.push(item.route),
            child: Container(
              constraints: const BoxConstraints(minHeight: 84),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(item.icon, size: 26, color: theme.colorScheme.primary),
                  const SizedBox(height: 8),
                  Text(item.label, style: theme.textTheme.titleSmall),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
