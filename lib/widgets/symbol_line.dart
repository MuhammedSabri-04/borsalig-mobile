// P06 – Sembol ve açıklaması
import 'package:flutter/material.dart';

/// `THYAO  Alım, 10 adet`: emir, işlem ve pozisyon satırının ilk satırı.
/// Sığmazsa alt satıra geçer, kısaltılmaz.
class SymbolLine extends StatelessWidget {
  const SymbolLine({super.key, required this.symbol, required this.text});

  final String symbol;
  final String text;

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    return Text.rich(
      TextSpan(
        style: styles.bodyLarge,
        children: [
          TextSpan(text: symbol, style: styles.titleLarge),
          const TextSpan(text: '  '),
          TextSpan(text: text),
        ],
      ),
    );
  }
}
