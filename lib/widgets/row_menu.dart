// P08 – Satır menüsü
import 'package:flutter/material.dart';

/// Satırın "⋮" menüsü. [child] verilirse simgenin yerine o çizilir.
class RowMenu extends StatelessWidget {
  const RowMenu({
    super.key,
    required this.tooltip,
    required this.options,
    this.enabled = true,
    this.child,
  });

  /// Simgenin adı, ör. "THYAO seçenekleri". [child] varsa okunmaz.
  final String tooltip;

  /// Seçeneğin metni ve seçilince yapılacak iş.
  final List<(String, VoidCallback)> options;
  final bool enabled;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final child = this.child;
    return PopupMenuButton<VoidCallback>(
      tooltip: child == null ? tooltip : '',
      enabled: enabled,
      icon: child == null ? const Icon(Icons.more_vert) : null,
      iconColor: scheme.onSurfaceVariant,
      color: scheme.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(4)),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      onSelected: (action) => action(),
      itemBuilder: (context) => [
        for (final (label, action) in options)
          PopupMenuItem(
            value: action,
            child: Text(label, style: theme.textTheme.bodyLarge),
          ),
      ],
      child: child,
    );
  }
}
