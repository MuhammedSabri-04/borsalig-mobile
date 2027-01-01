// P14 – Raporlar ekranı
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/models/report.dart';
import 'package:borsalig_mobile/providers/market_providers.dart';
import 'package:borsalig_mobile/providers/report_providers.dart';
import 'package:borsalig_mobile/screens/reports/report_charts.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/refresh_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Günün özeti: dört sayı ve iki grafik (FR-RPT-01). Veri ana sayfayla
/// ortaktır, oradan gelindiyse eldeki rapor hemen görünür.
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  bool _refreshing = false;

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    try {
      await ref.read(reportProvider.notifier).refresh();
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(reportProvider);
    // Grafik piyasa adlarını beklemez: liste gelene kadar kod yazılır.
    final markets = ref.watch(marketsProvider).value ?? const [];
    String nameOf(String code) =>
        markets.where((market) => market.code == code).firstOrNull?.name ??
        code;
    return Scaffold(
      appBar: const AppTopBar(title: 'Raporlar', showBack: true),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            if (_refreshing)
              const RefreshBar(message: 'Rapor yenileniyor')
            else if (value.hasValue && value.hasError)
              const StaleBar(message: 'Rapor güncellenemiyor'),
            Expanded(
              child: value.when(
                skipLoadingOnReload: true,
                skipLoadingOnRefresh: value.hasValue,
                skipError: true,
                loading: () => const LoadingView(),
                error: (error, _) => ErrorView(
                  error: error,
                  onRetry: () => ref.invalidate(reportProvider),
                ),
                // Flutter'ın yuvarlak göstergesi yerine kendi şeridimiz (M33).
                data: (report) => RefreshIndicator.noSpinner(
                  onRefresh: _refresh,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: _Report(report: report, nameOf: nameOf),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Report extends StatelessWidget {
  const _Report({required this.report, required this.nameOf});

  final Report report;
  final String Function(String marketCode) nameOf;

  @override
  Widget build(BuildContext context) {
    final Report(:topInstruments, :volumeByMarket) = report;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _NumberRow(
          _Number(
            Formatters.quantity(report.activeUserCount),
            'Aktif kullanıcı',
          ),
          _Number(Formatters.quantity(report.activeLeagueCount), 'Aktif lig'),
        ),
        _NumberRow(
          _Number(Formatters.quantity(report.todayTradeCount), 'Bugünkü işlem'),
          _Number(Formatters.money(report.todayVolume), 'Bugünkü hacim'),
        ),
        // Karar listelere bakılarak verilir, sayıya değil: grafiğe boş liste
        // verilmez.
        if (topInstruments.isEmpty && volumeByMarket.isEmpty)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'Bugün henüz işlem yok',
              style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        if (topInstruments.isNotEmpty)
          _ChartSection(
            title: 'Bugün en çok işlem gören varlıklar',
            child: TopInstrumentsChart(items: topInstruments),
          ),
        if (topInstruments.isNotEmpty && volumeByMarket.isNotEmpty)
          const Divider(),
        if (volumeByMarket.isNotEmpty)
          _ChartSection(
            title: 'Bugünkü hacmin piyasalara dağılımı',
            child: MarketVolumeChart(items: volumeByMarket, nameOf: nameOf),
          ),
      ],
    );
  }
}

/// Yan yana iki sayı, aralarında ve altlarında ince çizgi.
class _NumberRow extends StatelessWidget {
  const _NumberRow(this.left, this.right);

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    final line = BorderSide(
      color: Theme.of(context).colorScheme.outlineVariant,
    );
    return DecoratedBox(
      decoration: BoxDecoration(border: Border(bottom: line)),
      // Ortadaki çizgi satırın bütün yüksekliğini kaplar.
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(border: Border(right: line)),
                child: left,
              ),
            ),
            Expanded(child: right),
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
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          // Küçülen sayının adı da yanındakiyle aynı hizada durur.
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Uzun tutar kesilmez, sığana kadar küçülür. Tek satır olduğu
            // söylenmezse `IntrinsicHeight` alt satıra inecek gibi yer ayırır.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                softWrap: false,
                style: theme.textTheme.displaySmall,
              ),
            ),
            Text(
              label,
              style: theme.textTheme.bodyMedium!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartSection extends StatelessWidget {
  const _ChartSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        const SizedBox(height: 12),
        child,
      ],
    ),
  );
}
