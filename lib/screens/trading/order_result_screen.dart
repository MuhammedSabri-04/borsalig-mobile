// P06 – Emir sonucu ekranı
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/widgets/action_bar.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/info_row.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Emir formunun sonuç sayfasına verdiği nesne. Emirde portföyün adı yoktur.
class OrderOutcome {
  const OrderOutcome({required this.order, required this.portfolioName});

  final Order order;
  final String portfolioName;
}

/// Alınan emrin cevaptaki değerleri (FR-TRD-02, 03, 10). Sonuç HTTP koduna
/// göre değil emrin durumuna göre yazılır.
class OrderResultScreen extends StatelessWidget {
  const OrderResultScreen({super.key, required this.outcome});

  final OrderOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final order = outcome.order;
    final quantity = Formatters.quantity(order.quantity);
    final isSell = order.side == OrderSide.sell;
    final (icon, title, message) = switch (order.status) {
      OrderStatus.filled => (
        Icons.check,
        'Emir gerçekleşti',
        '$quantity adet ${order.symbol} ${isSell ? 'sattın' : 'aldın'}.',
      ),
      OrderStatus.pending => (
        Icons.schedule,
        'Emrin kuyruğa alındı',
        'Piyasa açılınca açılış fiyatından gerçekleşecek.',
      ),
      // Backend başka durum dönmez. Dönerse durumun adı yazılır.
      _ => (
        Icons.info_outline,
        order.statusLabel,
        '${order.sideLabel}, $quantity adet ${order.symbol}',
      ),
    };
    return Scaffold(
      appBar: const AppTopBar(title: 'Emir sonucu', showBack: true),
      body: ActionBarBody(
        actions: ActionBar(
          child: ButtonPair(
            first: OutlinedButton(
              onPressed: () => context.pushReplacement(Routes.orders),
              child: const Text('Emirlerim'),
            ),
            second: FilledButton(
              onPressed: () => context.go(Routes.portfolio),
              child: const Text('Portföye git'),
            ),
          ),
        ),
        children: [
          _Header(icon: icon, title: title, message: message),
          if (order.status == OrderStatus.pending) ...[
            InfoRow(
              label: 'Emir',
              value: '${order.sideLabel}, $quantity adet ${order.symbol}',
            ),
            if (order.reservedAmount case final amount?)
              InfoRow(label: 'Bloke tutar', value: Formatters.money(amount)),
            if (order.reservedQuantity case final reserved?)
              InfoRow(
                label: 'Bloke adet',
                value: '${Formatters.quantity(reserved)} adet',
              ),
          ],
          if (order.price case final price?)
            InfoRow(label: 'Fiyat', value: '${Formatters.price(price)} ₺'),
          if (order.commission case final commission?)
            InfoRow(label: 'Komisyon', value: Formatters.money(commission)),
          InfoRow(label: 'Portföy', value: outcome.portfolioName),
          if (order.executedAt case final time?)
            InfoRow(label: 'Gerçekleşme', value: Formatters.dateTime(time))
          else
            InfoRow(
              label: 'Verilme',
              value: Formatters.dateTime(order.createdAt),
            ),
        ],
      ),
    );
  }
}

/// Üst bandın devamı: simge, sonuç ve açıklaması.
class _Header extends StatelessWidget {
  const _Header({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    final colors = AppColors.of(context);
    return Container(
      color: colors.band,
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: colors.accent,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 30, color: colors.onAccent),
          ),
          const SizedBox(height: 16),
          Semantics(
            liveRegion: true,
            child: Text(
              title,
              style: styles.displaySmall!.copyWith(color: colors.onBand),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            style: styles.bodyLarge!.copyWith(color: colors.onBandSoft),
          ),
        ],
      ),
    );
  }
}
