// P06 – İki uçlu liste satırı, P10 – en az genişlik verilebilir
import 'package:flutter/material.dart';

/// Solda açıklama, sağda tutar. Dar ekranda veya büyük yazıda tutar alt satıra
/// iner, kısaltılmaz.
class SplitRow extends StatelessWidget {
  const SplitRow({
    super.key,
    required this.left,
    required this.right,
    this.minWidth = 240,
  });

  static const _rightShare = 0.55;

  final Widget left;
  final Widget right;

  /// İki ucun yan yana durması için gereken en az genişlik. Yazı bir kat
  /// büyüyünce bu da bir kat büyür.
  final double minWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      if (width < MediaQuery.textScalerOf(context).scale(minWidth)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            left,
            const SizedBox(height: 4),
            Align(alignment: Alignment.centerRight, child: right),
          ],
        );
      }
      return Row(
        children: [
          Expanded(child: left),
          const SizedBox(width: 12),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width * _rightShare),
            child: right,
          ),
        ],
      );
    },
  );
}
