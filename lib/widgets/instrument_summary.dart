// P08 – Varlık özeti
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/models/instrument.dart';
import 'package:borsalig_mobile/widgets/price_text.dart';
import 'package:flutter/material.dart';

/// Varlıkla ilgili formun üstü: sembol, ad ve güncel fiyat.
class InstrumentSummary extends StatelessWidget {
  const InstrumentSummary({super.key, required this.instrument});

  final Instrument instrument;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Container(
        color: AppColors.of(context).surfaceSoft,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(instrument.symbol, style: theme.textTheme.titleLarge),
                  Text(
                    instrument.name,
                    style: theme.textTheme.bodyMedium!.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            PriceText(price: instrument.currentPrice),
          ],
        ),
      ),
    );
  }
}
