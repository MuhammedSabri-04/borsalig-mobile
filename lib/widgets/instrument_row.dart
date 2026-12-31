// P05 – Varlık satırı, P08 – not, "Pasif" rozeti ve satır menüsü
import 'package:borsalig_mobile/models/priced_instrument.dart';
import 'package:borsalig_mobile/widgets/price_text.dart';
import 'package:borsalig_mobile/widgets/status_badge.dart';
import 'package:flutter/material.dart';

/// Sembol, ad, altında [note] ve fiyat. Yer kalmazsa ad kısalır, sembol ve
/// fiyat tam yazılır.
class InstrumentRow extends StatelessWidget {
  const InstrumentRow({
    super.key,
    required this.symbol,
    required this.name,
    required this.price,
    this.note,
    this.isPassive = false,
    this.direction = .none,
    this.trailing,
    this.onTap,
  });

  static const _symbolWidth = 82.0;

  /// Daha uzun sembol kesilmez, sığana kadar küçülür. Menülü satırda yer
  /// daha azdır.
  static const _symbolMaxWidth = 140.0;
  static const _symbolMaxWidthWithMenu = 100.0;

  final String symbol;
  final String name;
  final double price;

  /// Adın altındaki kısa metin, ör. piyasa kodu.
  final String? note;

  /// "Pasif" rozeti.
  final bool isPassive;
  final PriceDirection direction;

  /// Satırın sağındaki menü. Dokunma alanının dışındadır, ekran okuyucu onu
  /// ayrı bir öğe olarak okur.
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final note = this.note;
    final trailing = this.trailing;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        children: [
          Expanded(
            // Ekran okuyucu satırı tek cümle okur.
            child: MergeSemantics(
              child: InkWell(
                onTap: onTap,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 64),
                  padding: EdgeInsets.fromLTRB(
                    20,
                    8,
                    trailing == null ? 20 : 4,
                    8,
                  ),
                  child: Row(
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: _symbolWidth,
                          maxWidth: trailing == null
                              ? _symbolMaxWidth
                              : _symbolMaxWidthWithMenu,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            symbol,
                            maxLines: 1,
                            softWrap: false,
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyLarge,
                            ),
                            if (note != null)
                              Text(
                                note,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall!.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            if (isPassive)
                              // Çok dar yerde bölünmez, küçülür.
                              const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: StatusBadge(
                                  label: 'Pasif',
                                  tone: BadgeTone.gray,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      PriceText(price: price, direction: direction),
                    ],
                  ),
                ),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
