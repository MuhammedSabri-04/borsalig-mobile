// P05 – Fiyat grafiği
import 'dart:math';

import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/models/price_point.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// Fiyat geçmişinin tek çizgisi. [points] eskiden yeniye sıralıdır.
class PriceChart extends StatelessWidget {
  const PriceChart({super.key, required this.symbol, required this.points});

  /// Yükleme ve hata görünümü de bu yüksekliği korur, sayfa zıplamaz.
  static const height = 240.0;

  final String symbol;
  final List<PricePoint> points;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timeStyle = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    if (points.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(
            'Henüz fiyat geçmişi yok',
            style: theme.textTheme.bodyLarge!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    final prices = [for (final point in points) point.price];
    final lowest = prices.reduce(min);
    final highest = prices.reduce(max);
    return Semantics(
      label:
          '$symbol fiyat grafiği, son ${Formatters.quantity(points.length)} '
          'kayıt, en düşük ${Formatters.price(lowest)}, '
          'en yüksek ${Formatters.price(highest)}',
      // Çizgi ve zamanlar ekran okuyucuya tek cümleyle anlatılır.
      child: ExcludeSemantics(
        child: Column(
          children: [
            SizedBox(
              height: height,
              child: LineChart(
                _chartData(theme, lowest, highest),
                duration: Duration.zero,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: points.length == 1
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  Formatters.shortDateTime(points.first.recordedAt),
                  style: timeStyle,
                ),
                if (points.length > 1)
                  Text(
                    Formatters.shortDateTime(points.last.recordedAt),
                    style: timeStyle,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  LineChartData _chartData(ThemeData theme, double lowest, double highest) {
    final scheme = theme.colorScheme;
    // Yatay eksen geçen süredir (dakika), kayıt sırası değil: sunucu uyurken
    // kayıt yazılmaz, aradaki boşluk grafikte de boşluk olarak görünür.
    final start = points.first.recordedAt;
    final spots = [
      for (final PricePoint(:price, :recordedAt) in points)
        FlSpot(recordedAt.difference(start).inSeconds / 60, price),
    ];
    final lastX = spots.last.x;
    // Çizgi kenarlara yapışmaz. Bütün fiyatlar eşitse aralık sıfır olurdu.
    final padding = highest == lowest
        ? highest * 0.01
        : (highest - lowest) * 0.05;

    return LineChartData(
      minX: lastX == 0 ? -1 : 0,
      maxX: lastX == 0 ? 1 : lastX,
      minY: lowest - padding,
      maxY: highest + padding,
      titlesData: const FlTitlesData(show: false),
      gridData: const FlGridData(show: false),
      borderData: FlBorderData(
        border: Border.symmetric(
          horizontal: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          color: scheme.primary,
          barWidth: 2,
          // Tek kayıtta çizgi olmaz, nokta çizilir.
          dotData: FlDotData(show: points.length == 1),
        ),
      ],
      lineTouchData: LineTouchData(
        // Boşluğa dokununca da en yakın kayıt gösterilir.
        touchSpotThreshold: double.infinity,
        getTouchedSpotIndicator: (_, indexes) => [
          for (final _ in indexes)
            TouchedSpotIndicatorData(
              FlLine(color: scheme.outline, strokeWidth: 1),
              FlDotData(
                getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                  radius: 5,
                  color: scheme.primary,
                  strokeWidth: 2,
                  strokeColor: scheme.surface,
                ),
              ),
            ),
        ],
        touchTooltipData: LineTouchTooltipData(
          fitInsideHorizontally: true,
          fitInsideVertically: true,
          maxContentWidth: 180,
          getTooltipColor: (_) => scheme.onSurface,
          getTooltipItems: (touched) => [
            for (final spot in touched)
              LineTooltipItem(
                '${Formatters.price(spot.y)} ₺\n'
                '${Formatters.shortDateTime(points[spot.spotIndex].recordedAt)}',
                theme.textTheme.labelMedium!.copyWith(color: scheme.surface),
              ),
          ],
        ),
      ),
    );
  }
}
