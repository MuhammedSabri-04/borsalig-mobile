// P05 – Fiyat grafiği testleri
import 'package:borsalig_mobile/models/price_point.dart';
import 'package:borsalig_mobile/screens/markets/price_chart.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/pump_app.dart';
import '../../support/test_market_data.dart';

void main() {
  PricePoint point(int hour, int minute, double price) => PricePoint(
    price: price,
    recordedAt: DateTime(2026, 12, 24, hour, minute),
  );

  Future<LineChartData> pumpChart(
    WidgetTester tester,
    List<PricePoint> points,
  ) async {
    await pumpApp(tester, PriceChart(symbol: 'THYAO', points: points));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    return tester.widget<LineChart>(find.byType(LineChart)).data;
  }

  testWidgets('FR-MKT-05 geçmiş boşsa grafik yerine metin görünür', (
    tester,
  ) async {
    await pumpApp(tester, const PriceChart(symbol: 'THYAO', points: []));
    expect(find.text('Henüz fiyat geçmişi yok'), findsOneWidget);
    expect(find.byType(LineChart), findsNothing);
  });

  testWidgets('FR-MKT-05 tek kayıt nokta olarak çizilir', (tester) async {
    final data = await pumpChart(tester, [point(14, 12, 318.4)]);
    expect(data.lineBarsData.single.dotData.show, isTrue);
    expect(data.minX, lessThan(data.maxX));
    expect(find.text('24.12 14:12'), findsOneWidget);
  });

  testWidgets('FR-MKT-05 bütün fiyatlar eşitken çizgi ortada düz kalır', (
    tester,
  ) async {
    final data = await pumpChart(tester, [
      point(14, 0, 200),
      point(14, 1, 200),
      point(14, 2, 200),
    ]);
    expect((data.minY, data.maxY), (198, 202));
    expect(data.lineBarsData.single.dotData.show, isFalse);
  });

  testWidgets('FR-MKT-05 yatay eksen kayıt zamanıdır, sırası değil', (
    tester,
  ) async {
    // Sunucu iki kayıt arasında iki saat uyumuş.
    final data = await pumpChart(tester, [
      point(13, 30, 100),
      point(13, 31, 110),
      point(15, 31, 120),
    ]);
    expect([for (final s in data.lineBarsData.single.spots) s.x], [0, 1, 121]);
    expect((data.minY, data.maxY), (99, 121));
    expect(find.text('24.12 13:30'), findsOneWidget);
    expect(find.text('24.12 15:31'), findsOneWidget);
  });

  testWidgets('FR-MKT-05 dokunulan noktada fiyat ve zaman yazar', (
    tester,
  ) async {
    final data = await pumpChart(tester, [
      point(14, 11, 311.79),
      point(14, 12, 318.4),
    ]);
    final bar = data.lineBarsData.single;
    final items = data.lineTouchData.touchTooltipData.getTooltipItems([
      LineBarSpot(bar, 0, bar.spots.last),
    ]);
    expect(items.single!.text, '318,40 ₺\n24.12 14:12');

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(LineChart)),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('FR-MKT-05 1.000 kayıt çizilir ve tek cümle okunur', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final data = await pumpChart(tester, pricePoints(1000));
    expect(data.lineBarsData.single.spots, hasLength(1000));
    expect(
      find.bySemanticsLabel(RegExp('^THYAO fiyat grafiği, son 1.000 kayıt')),
      findsOneWidget,
    );

    await pumpChart(tester, [point(14, 11, 318.4), point(14, 12, 311.79)]);
    expect(
      find.bySemanticsLabel(
        'THYAO fiyat grafiği, son 2 kayıt, en düşük 311,79, '
        'en yüksek 318,40',
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('24.12 14:11'), findsNothing);
    semantics.dispose();
  });
}
