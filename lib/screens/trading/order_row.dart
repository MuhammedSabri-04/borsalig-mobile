// P06 – Emir satırı
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/widgets/permission_gate.dart';
import 'package:borsalig_mobile/widgets/status_badge.dart';
import 'package:borsalig_mobile/widgets/symbol_line.dart';
import 'package:flutter/material.dart';

/// Bir emir: ne istendi, durumu ve sonucu (FR-TRD-18).
class OrderRow extends StatelessWidget {
  const OrderRow({super.key, required this.order, required this.onCancel});

  final Order order;

  /// İptal isteği sürerken null, buton kilitlenir.
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final soft = theme.textTheme.bodySmall!.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final detail = _detail;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SymbolLine(
                  symbol: order.symbol,
                  text:
                      '${order.sideLabel}, '
                      '${Formatters.quantity(order.quantity)} adet',
                ),
              ),
              const SizedBox(width: 12),
              StatusBadge(label: order.statusLabel, tone: _tone),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (detail != null)
                      Text(detail, style: theme.textTheme.bodyMedium),
                    Text(Formatters.dateTime(order.createdAt), style: soft),
                    if (order.executedAt case final time?)
                      Text(
                        'Gerçekleşme ${Formatters.dateTime(time)}',
                        style: soft,
                      ),
                  ],
                ),
              ),
              if (order.status == OrderStatus.pending)
                PermissionGate(
                  permission: Permissions.orderCancel,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      foregroundColor: scheme.error,
                      side: BorderSide(
                        color: onCancel == null
                            ? scheme.outlineVariant
                            : scheme.error,
                        width: 2,
                      ),
                    ),
                    onPressed: onCancel,
                    child: const Text('İptal et'),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  BadgeTone get _tone => switch (order.status) {
    OrderStatus.pending => BadgeTone.yellow,
    OrderStatus.filled => BadgeTone.green,
    OrderStatus.rejected => BadgeTone.red,
    OrderStatus.cancelled || null => BadgeTone.gray,
  };

  /// Bütün değerler cevaptandır, burada hesaplanmaz.
  String? get _detail => switch (order) {
    Order(status: OrderStatus.filled, :final price?, :final commission?) =>
      '${Formatters.price(price)} ₺, komisyon ${Formatters.money(commission)}',
    Order(status: OrderStatus.pending, :final reservedAmount?) =>
      'Bloke ${Formatters.money(reservedAmount)}',
    Order(status: OrderStatus.pending, :final reservedQuantity?) =>
      'Bloke ${Formatters.quantity(reservedQuantity)} adet',
    Order(status: OrderStatus.rejected, :final rejectReason) => rejectReason,
    _ => null,
  };
}
