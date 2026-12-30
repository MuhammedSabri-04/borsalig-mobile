// P05 – Sekme şeridi
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/widgets/equal_columns.dart';
import 'package:flutter/material.dart';

/// Eşit genişlikte sekmeler. Seçili olanın altında 4 dp çizgi vardır.
class AppTabs extends StatelessWidget {
  const AppTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.onBand = false,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  /// Petrol bant üstündeyse yazı ve çizgi açık renktir.
  final bool onBand;

  @override
  Widget build(BuildContext context) => EqualColumns(
    children: [
      for (final (index, label) in labels.indexed)
        _Tab(
          label: label,
          selected: index == selected,
          onBand: onBand,
          onTap: () => onChanged(index),
        ),
    ],
  );
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.selected,
    required this.onBand,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool onBand;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AppColors.of(context);
    final (active, passive, line) = onBand
        ? (colors.onBand, colors.onBandSoft, colors.accent)
        : (scheme.primary, scheme.onSurfaceVariant, scheme.primary);
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? line : Colors.transparent,
                width: 4,
              ),
            ),
          ),
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            style:
                (selected
                        ? theme.textTheme.titleSmall!
                        : theme.textTheme.bodyLarge!)
                    .copyWith(color: selected ? active : passive),
          ),
        ),
      ),
    );
  }
}
