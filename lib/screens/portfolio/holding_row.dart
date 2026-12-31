// P06 – Pozisyon satırı, P08 – ortak satır menüsü
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/models/portfolio.dart';
import 'package:borsalig_mobile/widgets/permission_gate.dart';
import 'package:borsalig_mobile/widgets/profit_loss_text.dart';
import 'package:borsalig_mobile/widgets/row_menu.dart';
import 'package:borsalig_mobile/widgets/split_row.dart';
import 'package:borsalig_mobile/widgets/symbol_line.dart';
import 'package:flutter/material.dart';

/// Portföydeki bir varlık. Bütün değerler backend'den geldiği gibidir.
class HoldingRow extends StatelessWidget {
  const HoldingRow({
    super.key,
    required this.holding,
    required this.onTap,
    required this.onOrder,
  });

  final Holding holding;
  final VoidCallback onTap;

  /// "⋮" menüsünden seçilen yön. Portföyle emir verilemiyorsa null, menü
  /// çizilmez.
  final ValueChanged<OrderSide>? onOrder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final onOrder = this.onOrder;
    final reserved = holding.reservedQuantity;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  12,
                  onOrder == null ? 20 : 4,
                  12,
                ),
                child: SplitRow(
                  left: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SymbolLine(
                        symbol: holding.symbol,
                        text: [
                          '${Formatters.quantity(holding.quantity)} adet',
                          if (reserved > 0)
                            '${Formatters.quantity(reserved)} bloke',
                        ].join(', '),
                      ),
                      Text(
                        'Maliyet ${Formatters.price(holding.avgCost)}, '
                        'şimdi ${Formatters.price(holding.currentPrice)}',
                        style: theme.textTheme.bodySmall!.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  right: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        Formatters.money(holding.marketValue),
                        style: theme.textTheme.titleSmall,
                      ),
                      ProfitLossText(
                        amount: holding.profitLoss,
                        percent: holding.profitLossPercent,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (onOrder != null)
            PermissionGate(
              permission: Permissions.orderCreate,
              child: RowMenu(
                tooltip: '${holding.symbol} seçenekleri',
                options: [
                  ('Al', () => onOrder(OrderSide.buy)),
                  ('Sat', () => onOrder(OrderSide.sell)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
