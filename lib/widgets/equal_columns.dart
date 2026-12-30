// P05 – Eşit genişlikte sütunlar
import 'package:flutter/material.dart';

/// Sütunları eşit genişlikte yan yana dizer. Metinler sığmazsa (büyük yazı,
/// dar ekran) kısaltmaz, şerit yatay kayar.
class EqualColumns extends StatelessWidget {
  const EqualColumns({
    super.key,
    required this.children,
    this.minColumnWidth = 0,
  });

  final List<Widget> children;
  final double minColumnWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: constraints.maxWidth),
        // `IntrinsicWidth` bütün sütunlara en geniş metnin genişliğini verir.
        child: IntrinsicWidth(
          child: Row(
            children: [
              for (final child in children)
                Expanded(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: minColumnWidth),
                    child: child,
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
