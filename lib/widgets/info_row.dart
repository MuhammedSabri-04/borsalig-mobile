// P05 – Bilgi satırı, P11 – değeri rozet olan satır
import 'package:borsalig_mobile/widgets/status_badge.dart';
import 'package:flutter/material.dart';

/// Solda etiket, sağda değer. Uzun değer alt satıra geçer, kesilmez.
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.tone,
  });

  final String label;
  final String value;

  /// Doluysa değer bu renkte bir [StatusBadge]'dir.
  final BadgeTone? tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tone = this.tone;
    return MergeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: theme.textTheme.bodyLarge!.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: tone == null
                  ? Text(
                      value,
                      textAlign: TextAlign.end,
                      style: theme.textTheme.titleSmall,
                    )
                  : Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: StatusBadge(label: value, tone: tone),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
