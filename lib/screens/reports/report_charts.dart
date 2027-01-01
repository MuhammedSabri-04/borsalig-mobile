// P14 – Rapor grafikleri
import 'dart:math';

import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/models/report.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// Değer değişince çubuk ve dilim yeni boyuna bu sürede geçer.
Duration _transition(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : const Duration(milliseconds: 150);

/// En çok işlem gören varlıklar: solda sembol, ortada çubuk, sağda işlem
/// sayısı. [items] backend'in sırasıyla çizilir ve boş verilmez.
class TopInstrumentsChart extends StatelessWidget {
  const TopInstrumentsChart({super.key, required this.items});

  static const _barWidth = 24.0;
  static const _gap = 10.0;

  final List<TopInstrument> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final symbolStyle = theme.textTheme.titleSmall!;
    final countStyle = theme.textTheme.titleMedium!;
    final counts = [
      for (final item in items) Formatters.quantity(item.tradeCount),
    ];
    final symbols = [for (final item in items) item.symbol];
    final summary = [
      for (final (i, symbol) in symbols.indexed) '$symbol ${counts[i]}',
    ];
    return Semantics(
      label: 'En çok işlem gören varlıklar: ${summary.join(', ')}',
      // Çubuklar ve yazılar ekran okuyucuya tek cümleyle anlatılır.
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final symbolSize = _sizeOf(context, symbols, symbolStyle);
            final countSize = _sizeOf(context, counts, countStyle);
            // Uzun sembol kısalır, yoksa çubuğa yer kalmazdı.
            final symbolWidth = min(symbolSize.width, constraints.maxWidth / 2);
            // Büyük yazı çubuktan yüksek olabilir.
            final rowHeight =
                max(_barWidth, max(symbolSize.height, countSize.height)) + _gap;
            return SizedBox(
              height: rowHeight * items.length,
              child: BarChart(
                _chartData(
                  color: theme.colorScheme.primary,
                  // Grafik sağa yatırıldığı için alt eksen solda, üst eksen
                  // sağda durur.
                  symbols: _titles(symbols, symbolStyle, symbolWidth),
                  counts: _titles(counts, countStyle, countSize.width),
                ),
                duration: _transition(context),
              ),
            );
          },
        ),
      ),
    );
  }

  BarChartData _chartData({
    required Color color,
    required AxisTitles symbols,
    required AxisTitles counts,
  }) => BarChartData(
    rotationQuarterTurns: 1,
    alignment: BarChartAlignment.spaceAround,
    minY: 0,
    // En uzun çubuk ilk varlıktır, liste çoktan aza gelir.
    maxY: items.first.tradeCount.toDouble(),
    barGroups: [
      for (final (i, item) in items.indexed)
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: item.tradeCount.toDouble(),
              width: _barWidth,
              color: color,
              borderRadius: BorderRadius.zero,
            ),
          ],
        ),
    ],
    titlesData: FlTitlesData(
      leftTitles: const AxisTitles(),
      rightTitles: const AxisTitles(),
      bottomTitles: symbols,
      topTitles: counts,
    ),
    gridData: const FlGridData(show: false),
    borderData: FlBorderData(show: false),
    barTouchData: const BarTouchData(enabled: false),
  );

  /// Eksen yazıları. `SideTitleWidget` grafikle birlikte dönen metni düzeltir.
  AxisTitles _titles(List<String> texts, TextStyle style, double width) {
    const space = 10.0;
    return AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: width + space,
        getTitlesWidget: (x, meta) => SideTitleWidget(
          meta: meta,
          space: space,
          child: SizedBox(
            width: width,
            child: Text(
              texts[x.toInt()],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
        ),
      ),
    );
  }

  /// En geniş ve en yüksek metnin ölçüsü. Eksen yazısına ayrılan yer çizimden
  /// önce verilir, bu yüzden metin burada ölçülür.
  static Size _sizeOf(
    BuildContext context,
    List<String> texts,
    TextStyle style,
  ) {
    var width = 0.0;
    var height = 0.0;
    for (final text in texts) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      width = max(width, painter.width);
      height = max(height, painter.height);
      painter.dispose();
    }
    return Size(width.ceilToDouble(), height.ceilToDouble());
  }
}

/// Hacmin piyasalara dağılımı: pasta ve yanında her piyasanın rengi, adı ve
/// tutarı. Yüzde yazılmaz (M38). [items] boş verilmez.
class MarketVolumeChart extends StatelessWidget {
  const MarketVolumeChart({
    super.key,
    required this.items,
    required this.nameOf,
  });

  static const _diameter = 132.0;

  final List<MarketVolume> items;

  /// Piyasa kodundan ad.
  final String Function(String marketCode) nameOf;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final summary = [
      for (final item in items)
        '${nameOf(item.marketCode)} '
            '${Formatters.money(item.volume).replaceFirst('₺', 'lira')}',
    ];
    return Semantics(
      label: 'Hacim: ${summary.join(', ')}',
      // Dilimler ve açıklama ekran okuyucuya tek cümleyle anlatılır.
      child: ExcludeSemantics(
        // Açıklama yana sığmazsa pastanın altına iner.
        child: Wrap(
          spacing: 26,
          runSpacing: 16,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox.square(
              dimension: _diameter,
              child: PieChart(
                PieChartData(
                  // İlk dilim saat 12'den başlar.
                  startDegreeOffset: -90,
                  centerSpaceRadius: 0,
                  sectionsSpace: 2,
                  sections: [
                    for (final item in items)
                      PieChartSectionData(
                        value: item.volume,
                        color: colors.marketColor(item.marketCode),
                        radius: _diameter / 2,
                        showTitle: false,
                      ),
                  ],
                  pieTouchData: PieTouchData(enabled: false),
                  borderData: FlBorderData(show: false),
                ),
                duration: _transition(context),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                for (final item in items)
                  _LegendItem(
                    color: colors.marketColor(item.marketCode),
                    name: nameOf(item.marketCode),
                    amount: Formatters.money(item.volume),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Pastanın açıklamasında bir piyasa.
class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.name,
    required this.amount,
  });

  final Color color;
  final String name;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: SizedBox.square(
            dimension: 14,
            child: ColoredBox(color: color),
          ),
        ),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: styles.titleMedium),
              Text(amount, style: styles.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
