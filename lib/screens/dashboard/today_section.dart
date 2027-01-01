// P10 – Ana sayfa: bugünkü işlem ve hacim
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/providers/report_providers.dart';
import 'package:borsalig_mobile/screens/dashboard/home_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Üst bandın devamında günün iki sayısı (FR-RPT-01). Backend'in hesapladığı
/// gibi yazılır.
class TodaySection extends ConsumerWidget {
  const TodaySection({super.key, required this.showTitle});

  /// Üst bantta başka başlık yazıyorsa sayıların neye ait olduğu yazılır.
  final bool showTitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    return HomeSection(
      value: ref.watch(reportProvider),
      onRetry: () => ref.invalidate(reportProvider),
      builder: (report) => Container(
        color: colors.band,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showTitle)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Semantics(
                  header: true,
                  child: Text(
                    'Bugün',
                    style: Theme.of(context).textTheme.titleMedium!
                        .copyWith(color: colors.onBand),
                  ),
                ),
              ),
            // Büyük yazıda veya uzun tutarda ikincisi alt satıra iner.
            Wrap(
              spacing: 32,
              runSpacing: 8,
              children: [
                _Number(Formatters.quantity(report.todayTradeCount), 'işlem'),
                _Number(Formatters.money(report.todayVolume), 'hacim'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Number extends StatelessWidget {
  const _Number(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    final colors = AppColors.of(context);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Uzun tutar kesilmez, sığana kadar küçülür.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: styles.displayMedium!.copyWith(color: colors.onBand),
            ),
          ),
          Text(
            label,
            style: styles.bodyLarge!.copyWith(color: colors.onBandSoft),
          ),
        ],
      ),
    );
  }
}
