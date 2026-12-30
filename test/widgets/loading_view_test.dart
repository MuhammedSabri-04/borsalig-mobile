// P03 – Yükleme görünümü testleri
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/rank_bars_indicator.dart';
import 'package:borsalig_mobile/widgets/skeleton_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump_app.dart';

void main() {
  /// Göstergedeki çubukların konumu.
  List<Rect> bars(WidgetTester tester) => tester
      .widgetList<Positioned>(
        find.descendant(
          of: find.byType(RankBarsIndicator),
          matching: find.byType(Positioned),
        ),
      )
      .map((bar) => Rect.fromLTWH(0, bar.top!, bar.width!, bar.height!))
      .toList();

  testWidgets('NFR-MOB-11 çubuklar yer değiştirir ve tur başa döner', (
    tester,
  ) async {
    await pumpApp(tester, const RankBarsIndicator(), animations: true);
    final start = bars(tester);
    expect(start.map((bar) => bar.top), [0, 8, 16]);

    await tester.pump(const Duration(milliseconds: 500));
    expect(bars(tester).map((bar) => bar.top), [8, 16, 0]);

    await tester.pump(const Duration(milliseconds: 1000));
    expect(bars(tester), start);
  });

  testWidgets('NFR-MOB-11 animasyon kapalıysa gösterge durur, metin kalır', (
    tester,
  ) async {
    await pumpApp(tester, const LoadingView());
    final start = bars(tester);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));

    expect(bars(tester), start);
    expect(find.text('Yükleniyor'), findsOneWidget);
  });

  testWidgets('NFR-MOB-02 liste yüklenirken iskelet satırlar görünür', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester, const LoadingView(skeleton: 4));

    expect(find.byType(SkeletonRow), findsNWidgets(4));
    expect(find.bySemanticsLabel('Yükleniyor'), findsOneWidget);
    semantics.dispose();
  });
}
