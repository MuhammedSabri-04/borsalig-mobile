// P06 – Kâr/zarar yazısı, P10 – başında kelime
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:flutter/material.dart';

/// `+840,00 ₺ (+%4,63)`: kâr yeşil, zarar kırmızı, sıfır nötr. Değerin işareti
/// sadece renk seçer, tutar ve yüzde backend'den geldiği gibidir (FR-PRT-04).
class ProfitLossText extends StatelessWidget {
  const ProfitLossText({
    super.key,
    required this.amount,
    this.percent,
    this.onAccent = false,
    this.withWord = false,
    this.style,
  });

  final double amount;
  final double? percent;

  /// Kehribar satırın üstündeyse koyu renkler kullanılır.
  final bool onAccent;

  /// Yanında etiketi olmayan tutarda: "Kâr +976,02 ₺".
  final bool withWord;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final percent = this.percent;
    final word = switch (amount) {
      > 0 => 'Kâr',
      < 0 => 'Zarar',
      _ => 'Kâr/zarar',
    };
    final money =
        '${withWord ? '$word ' : ''}${Formatters.signedMoney(amount)}';
    return Text(
      percent == null ? money : '$money (${Formatters.percent(percent)})',
      style: (style ?? Theme.of(context).textTheme.bodySmall!).copyWith(
        fontWeight: FontWeight.w600,
        color: switch (amount) {
          > 0 => onAccent ? colors.profitOnAccent : colors.profit,
          < 0 => onAccent ? colors.lossOnAccent : colors.loss,
          _ => onAccent ? colors.onAccent : null,
        },
      ),
    );
  }
}
