// P07 – Sıralama satırı, P10 – ana sayfadaki büyük satır
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/widgets/profit_loss_text.dart';
import 'package:borsalig_mobile/widgets/split_row.dart';
import 'package:flutter/material.dart';

/// Sıra, ad, toplam varlık ve kâr/zarar. Değerler backend'den geldiği
/// gibidir (INV-05). Başkasının portföyüne bağlantı yoktur (INV-07).
class RankRow extends StatelessWidget {
  const RankRow({
    super.key,
    required this.rank,
    required this.name,
    required this.totalValue,
    required this.profitLoss,
    this.isMe = false,
    this.medal = false,
    this.large = false,
    this.onTap,
  });

  /// Büyük satırda numaranın sütunu. Ana sayfadaki komşu satırlar da buna
  /// hizalanır.
  static const largeRankWidth = 56.0;

  final int rank;
  final String name;
  final double totalValue;
  final double profitLoss;

  /// Kullanıcının kendi satırı: kehribar zemin.
  final bool isMe;

  /// İlk üç sıranın numarası madalyanın içinde yazılır.
  final bool medal;

  /// Ana sayfadaki kendi satırı: numara ve tutar büyük, adın yerinde "Sen".
  final bool large;

  /// Sıralamada null, orada satıra dokunulmaz.
  final VoidCallback? onTap;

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
        '$word ${lira(profitLoss.abs())}${large ? ', sıralamayı aç' : ''}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final foreground = isMe ? colors.onAccent : theme.colorScheme.onSurface;
    final onTap = this.onTap;
    return Semantics(
      label: _sentence,
      excludeSemantics: true,
      button: onTap != null,
      onTap: onTap,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          _content(theme, colors, foreground),
          // Dokunma rengi satırın dolu zemininin üstüne çizilir.
          if (onTap != null)
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: onTap),
              ),
            ),
        ],
      ),
    );
  }

  Widget _content(ThemeData theme, AppColors colors, Color foreground) =>
      Container(
        constraints: BoxConstraints(minHeight: large ? 76 : 64),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isMe ? colors.accent : null,
          border: large
              ? null
              : Border(
                  bottom: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
        ),
        child: SplitRow(
          // Büyük numara ve tutar daha çok yer ister.
          minWidth: large ? 300 : 240,
          left: Row(
            children: [
              if (large)
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: largeRankWidth),
                  child: Text(
                    '$rank',
                    style: theme.textTheme.displayLarge!.copyWith(
                      color: foreground,
                    ),
                  ),
                )
              else
                _RankNumber(
                  rank: rank,
                  medalColor: medal ? colors.medalColor(rank) : null,
                  color: foreground,
                ),
              const SizedBox(width: 12),
              Expanded(
                child: large
                    ? _LargeLabel(color: foreground)
                    : Text(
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
                style:
                    (large
                            ? theme.textTheme.headlineSmall!
                            : theme.textTheme.titleSmall!)
                        .copyWith(color: foreground),
              ),
              ProfitLossText(amount: profitLoss, onAccent: isMe),
            ],
          ),
        ),
      );
}

class _LargeLabel extends StatelessWidget {
  const _LargeLabel({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Sen', style: styles.titleMedium!.copyWith(color: color)),
        Text('Sıralamayı aç', style: styles.bodySmall!.copyWith(color: color)),
      ],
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
