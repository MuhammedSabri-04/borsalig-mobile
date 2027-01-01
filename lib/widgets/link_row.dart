// P08 – Bağlantı satırı, P10 – solda simge
import 'package:flutter/material.dart';

/// Başka bir sayfayı açan satır: solda isteğe bağlı simge ve metin, sağda ok.
class LinkRow extends StatelessWidget {
  const LinkRow({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: scheme.onSurfaceVariant),
              const SizedBox(width: 12),
            ],
            Expanded(child: Text(label, style: theme.textTheme.titleSmall)),
            Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
