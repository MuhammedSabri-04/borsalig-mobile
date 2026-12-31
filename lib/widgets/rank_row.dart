// P07 – Sıralama satırı
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/widgets/profit_loss_text.dart';
import 'package:borsalig_mobile/widgets/split_row.dart';
import 'package:flutter/material.dart';

/// Sıra, ad, toplam varlık ve kâr/zarar. Değerler backend'den geldiği
/// gibidir (INV-05). Satıra dokunulmaz, portföye bağlantısı yoktur (INV-07).
class RankRow extends StatelessWidget {
  const RankRow({
    super.key,
    required this.rank,
    required this.name,
    required this.totalValue,
    required this.profitLoss,
    this.isMe = false,
    this.medal = false,
  });

  final int rank;
  final String name;
  final double totalValue;
  final double profitLoss;

  /// Kullanıcının kendi satırı: kehribar zemin.
  final bool isMe;

  /// İlk üç sıranın numarası madalyanın içinde yazılır.
  final bool medal;

  /// Ekran okuyucu satırı tek cümle okur.
  String get _sentence {
    String lira(double amount) =>
        Formatters.money(amount).replaceFirst('₺', 'lira');
    final word = switch (profitLoss) {
      > 0 => 'kâr',
      < 0 => 'zarar',
      _ => 'kâr/zarar',
    };
    return '$rank. sıra, ${isMe ? 'sen' : name}, ${lira(totalValue)}, '
        '$word ${lira(profitLoss.abs())}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final foreground = isMe ? colors.onAccent : theme.colorScheme.onSurface;
    return Semantics(
      label: _sentence,
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isMe ? colors.accent : null,
          border: Border(
            bottom: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
        ),
        child: SplitRow(
          left: Row(
            children: [
              _RankNumber(
                rank: rank,
                medalColor: medal ? colors.medalColor(rank) : null,
                color: foreground,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  name,
                  style:
                      (isMe
                              ? theme.textTheme.titleSmall!
                              : theme.textTheme.bodyLarge!)
                          .copyWith(color: foreground),
                ),
              ),
            ],
          ),
          right: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Formatters.money(totalValue),
                style: theme.textTheme.titleSmall!.copyWith(color: foreground),
              ),
              ProfitLossText(amount: profitLoss, onAccent: isMe),
            ],
          ),
        ),
      ),
    );
  }
}

class _RankNumber extends StatelessWidget {
  const _RankNumber({
    required this.rank,
    required this.medalColor,
    required this.color,
  });

  /// Üç haneli sıraya da yeter, adlar alt alta hizalı kalır.
  static const _size = 36.0;

  final int rank;

  /// Null: madalyasız.
  final Color? medalColor;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final medalColor = this.medalColor;
    final onMedal = AppColors.of(context).onAccent;
    return Container(
      constraints: const BoxConstraints(minWidth: _size, minHeight: _size),
      alignment: Alignment.center,
      decoration: medalColor == null
          ? null
          : ShapeDecoration(
              color: medalColor,
              shape: CircleBorder(side: BorderSide(color: onMedal, width: 1.5)),
            ),
      child: Text(
        '$rank',
        style: Theme.of(context).textTheme.titleLarge!
            .copyWith(color: medalColor == null ? color : onMedal),
      ),
    );
  }
}
