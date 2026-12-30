// P05 – Yönüyle fiyat
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/models/priced_instrument.dart';
import 'package:flutter/material.dart';

/// Son yenilemede artan fiyat yeşil ve yukarı oklu, düşen kırmızı ve aşağı
/// oklu yazılır (FR-MOB-15). Ok fiyatın solundadır, rakamlar yerinden oynamaz.
class PriceText extends StatelessWidget {
  const PriceText({
    super.key,
    required this.price,
    this.direction = .none,
    this.style,
  });

  final double price;
  final PriceDirection direction;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final style = this.style ?? Theme.of(context).textTheme.titleSmall!;
    final (color, icon, spoken) = switch (direction) {
      .up => (colors.profit, Icons.arrow_upward, ', yükseldi'),
      .down => (colors.loss, Icons.arrow_downward, ', düştü'),
      .none => (null, null, ''),
    };
    final text = Formatters.price(price);
    return Semantics(
      label: '$text lira$spoken',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 2),
          ],
          Text(
            text,
            maxLines: 1,
            softWrap: false,
            style: style.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
