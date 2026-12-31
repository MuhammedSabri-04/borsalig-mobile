// P06 – Sembol ve açıklaması, P08 – soluk hâli
import 'package:flutter/material.dart';

/// `THYAO  Alım, 10 adet`: emir, işlem ve pozisyon satırının ilk satırı.
/// Sığmazsa alt satıra geçer, kısaltılmaz.
class SymbolLine extends StatelessWidget {
  const SymbolLine({
    super.key,
    required this.symbol,
    required this.text,
    this.color,
  });

  final String symbol;
  final String text;

  /// Verilmezse temanın metin rengi.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    return Text.rich(
      TextSpan(
        style: styles.bodyLarge!.copyWith(color: color),
        children: [
          TextSpan(
            text: symbol,
            style: styles.titleLarge!.copyWith(color: color),
          ),
          const TextSpan(text: '  '),
          TextSpan(text: text),
        ],
      ),
    );
  }
}
