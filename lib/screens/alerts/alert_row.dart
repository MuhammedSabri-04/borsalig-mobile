// P08 – Alarm satırı
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/models/price_alert.dart';
import 'package:borsalig_mobile/widgets/row_menu.dart';
import 'package:borsalig_mobile/widgets/status_badge.dart';
import 'package:borsalig_mobile/widgets/symbol_line.dart';
import 'package:flutter/material.dart';

/// Bir alarm: koşul, hedef, durum ve zamanları (FR-ALR-03, 06). Tetiklenen
/// satır soluktur.
class AlertRow extends StatelessWidget {
  const AlertRow({
    super.key,
    required this.alert,
    required this.onTap,
    required this.onDelete,
  });

  final PriceAlert alert;
  final VoidCallback onTap;

  /// Silme isteği sürerken null, menü kilitlenir.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final onDelete = this.onDelete;
    final color = alert.active ? scheme.onSurface : scheme.onSurfaceVariant;
    final soft = theme.textTheme.bodySmall!.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        children: [
          Expanded(
            // Ekran okuyucu satırı tek cümle okur.
            child: MergeSemantics(
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 4, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: SymbolLine(
                              symbol: alert.symbol,
                              text: alert.conditionLabel,
                              color: color,
                            ),
                          ),
                          const SizedBox(width: 12),
                          StatusBadge(
                            label: alert.statusLabel,
                            tone: alert.active
                                ? BadgeTone.green
                                : BadgeTone.gray,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${Formatters.price(alert.targetPrice)} ₺',
                        style: theme.textTheme.titleSmall!.copyWith(
                          color: color,
                        ),
                      ),
                      Text(
                        'Kuruldu ${Formatters.dateTime(alert.createdAt)}',
                        style: soft,
                      ),
                      if (alert.triggeredAt case final time?)
                        Text(
                          'Tetiklendi ${Formatters.dateTime(time)}',
                          style: soft,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          RowMenu(
            tooltip: '${alert.symbol} alarmı seçenekleri',
            enabled: onDelete != null,
            options: [('Sil', () => onDelete?.call())],
          ),
        ],
      ),
    );
  }
}
