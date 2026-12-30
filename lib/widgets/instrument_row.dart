// P05 – Varlık satırı
import 'package:borsalig_mobile/models/instrument.dart';
import 'package:borsalig_mobile/models/priced_instrument.dart';
import 'package:borsalig_mobile/widgets/price_text.dart';
import 'package:flutter/material.dart';

/// Sembol, ad ve piyasa, fiyat. Yer kalmazsa ad kısalır, sembol ve fiyat tam
/// yazılır.
class InstrumentRow extends StatelessWidget {
  const InstrumentRow({
    super.key,
    required this.instrument,
    this.direction = .none,
    this.onTap,
  });

  static const _symbolWidth = 82.0;

  /// Daha uzun sembol kesilmez, sığana kadar küçülür.
  static const _symbolMaxWidth = 140.0;

  final Instrument instrument;
  final PriceDirection direction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Ekran okuyucu satırı tek cümle okur.
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Row(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: _symbolWidth,
                  maxWidth: _symbolMaxWidth,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    instrument.symbol,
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
                      instrument.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge,
                    ),
                    Text(
                      instrument.marketCode,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              PriceText(price: instrument.currentPrice, direction: direction),
            ],
          ),
        ),
      ),
    );
  }
}
