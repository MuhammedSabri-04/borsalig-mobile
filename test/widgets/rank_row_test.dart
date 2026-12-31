// P07 – Sıralama satırı testleri
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/widgets/rank_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump_app.dart';

RankRow _row(
  int rank, {
  bool isMe = false,
  bool medal = true,
  double totalValue = 104285.4,
  double profitLoss = 4285.4,
}) => RankRow(
  rank: rank,
  name: 'Elif Demir',
  totalValue: totalValue,
  profitLoss: profitLoss,
  isMe: isMe,
  medal: medal,
);

void main() {
  /// Numaranın arkasındaki madalyanın rengi.
  Color? medalOf(WidgetTester tester, int rank) {
    final decoration = tester
        .widgetList<Container>(
          find.ancestor(
            of: find.text('$rank'),
            matching: find.byType(Container),
          ),
        )
        .map((container) => container.decoration)
        .whereType<ShapeDecoration>()
        .firstOrNull;
    return decoration?.color;
  }

  testWidgets('FR-LGE-12 madalya sadece ilk üç sırada ve açıkken vardır', (
    tester,
  ) async {
    await pumpApp(
      tester,
      Column(
        children: [
          for (final rank in [1, 2, 3, 4, 100]) _row(rank),
        ],
      ),
    );
    final colors = AppColors.light;
    expect(
      [
        for (final rank in [1, 2, 3, 4, 100]) medalOf(tester, rank),
      ],
      [
        colors.medalColor(1),
        colors.medalColor(2),
        colors.medalColor(3),
        null,
        null,
      ],
    );

    await pumpApp(tester, _row(1, medal: false));
    expect(medalOf(tester, 1), isNull);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('FR-LGE-12 kendi satırı kehribar zeminlidir', (tester) async {
    Color? background() {
      final box = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(RankRow),
              matching: find.byType(Container),
            )
            .first,
      );
      return (box.decoration! as BoxDecoration).color;
    }

    await pumpApp(tester, _row(4));
    expect(background(), isNull);
    await pumpApp(tester, _row(4, isMe: true));
    expect(background(), AppColors.light.accent);
    // Madalya kendi satırında da görünür.
    await pumpApp(tester, _row(2, isMe: true));
    expect(medalOf(tester, 2), AppColors.light.medalColor(2));
  });

  testWidgets('FR-LGE-12 ekran okuyucu satırı tek cümle okur', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final (row, sentence) in [
      (_row(3, isMe: true), '3. sıra, sen, 104.285,40 lira, kâr 4.285,40 lira'),
      (
        _row(4, totalValue: 97100.5, profitLoss: -2899.5),
        '4. sıra, Elif Demir, 97.100,50 lira, zarar 2.899,50 lira',
      ),
      (
        _row(1, totalValue: 100000, profitLoss: 0),
        '1. sıra, Elif Demir, 100.000,00 lira, kâr/zarar 0,00 lira',
      ),
    ]) {
      await pumpApp(tester, row);
      expect(find.bySemanticsLabel(sentence), findsOneWidget);
      expect(find.bySemanticsLabel('Elif Demir'), findsNothing);
    }
    semantics.dispose();
  });

  testWidgets('INV-05 değerler geldiği gibi yazılır', (tester) async {
    await pumpApp(tester, _row(7, totalValue: 90000, profitLoss: 12345.67));
    expect(find.text('90.000,00 ₺'), findsOneWidget);
    expect(find.text('+12.345,67 ₺'), findsOneWidget);
  });
}
