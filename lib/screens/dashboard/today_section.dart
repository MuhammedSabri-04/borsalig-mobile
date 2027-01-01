// P10 – Ana sayfa: bugünkü işlem ve hacim, P14 – Raporlara bağlantı
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/providers/report_providers.dart';
import 'package:borsalig_mobile/screens/dashboard/home_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Üst bandın devamında günün iki sayısı (FR-RPT-01). Backend'in hesapladığı
/// gibi yazılır. Bölümün tamamı Raporlar'ı açar.
class TodaySection extends ConsumerWidget {
  const TodaySection({super.key, required this.showTitle});

  /// Üst bantta başka başlık yazıyorsa sayıların neye ait olduğu yazılır.
  final bool showTitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final styles = Theme.of(context).textTheme;
    final colors = AppColors.of(context);
    return HomeSection(
      value: ref.watch(reportProvider),
      onRetry: () => ref.invalidate(reportProvider),
      builder: (report) => Semantics(
        button: true,
        child: Material(
          color: colors.band,
          child: InkWell(
            onTap: () => context.push(Routes.reports),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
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
                          style: styles.titleMedium!.copyWith(
                            color: colors.onBand,
                          ),
                        ),
                      ),
                    ),
                  // Büyük yazıda veya uzun tutarda ikincisi alt satıra iner.
                  Wrap(
                    spacing: 32,
                    runSpacing: 8,
                    children: [
                      _Number(
                        Formatters.quantity(report.todayTradeCount),
                        'işlem',
                      ),
                      _Number(Formatters.money(report.todayVolume), 'hacim'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Raporlara git',
                          style: styles.titleSmall!.copyWith(
                            color: colors.onBand,
                          ),
                        ),
                      ),
                      Icon(Icons.chevron_right, color: colors.onBandSoft),
                    ],
                  ),
                ],
              ),
            ),
          ),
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
    return Column(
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
    );
  }
}
