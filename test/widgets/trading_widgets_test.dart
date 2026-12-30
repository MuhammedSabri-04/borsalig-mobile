// P06 – Emir ve portföy widget'larının testleri
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/core/theme/app_theme.dart';
import 'package:borsalig_mobile/widgets/portfolio_picker.dart';
import 'package:borsalig_mobile/widgets/profit_loss_text.dart';
import 'package:borsalig_mobile/widgets/split_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump_app.dart';
import '../support/test_portfolio_data.dart';

void main() {
  group('PortfolioPicker', () {
    testWidgets('FR-PRT-02 kişisel portföy ilk sırada, ligler durumlarıyla', (
      tester,
    ) async {
      final chosen = <int>[];
      await pumpApp(
        tester,
        Align(
          alignment: Alignment.topCenter,
          child: PortfolioPicker(
            portfolios: [
              campusLeague,
              pendingLeague,
              finishedLeague,
              leftLeague,
              personal,
            ],
            selectedId: personal.id,
            onChanged: chosen.add,
          ),
        ),
      );
      expect(find.text('Kişisel portföy'), findsOneWidget);
      await tester.tap(find.byType(PortfolioPicker));
      await tester.pumpAndSettle();
      final rows = [
        for (final row in tester.widgetList<MenuItemButton>(
          find.byType(MenuItemButton),
        ))
          [
            for (final text in tester.widgetList<Text>(
              find.descendant(
                of: find.byWidget(row),
                matching: find.byType(Text),
              ),
            ))
              text.data,
          ],
      ];
      expect(rows, [
        ['Kişisel portföy'],
        ['Kampüs Ligi', 'Devam ediyor'],
        ['Bahar Ligi', 'Başlamadı'],
        ['Güz Ligi', 'Bitti'],
        ['Yaz Ligi', 'Ayrıldın'],
      ]);
      await tester.tap(find.text('Kampüs Ligi'));
      await tester.pumpAndSettle();
      expect(chosen, [campusLeague.id]);
    });

    testWidgets('NFR-MOB-01 100 karakterlik lig adı kısalır, durumu tam '
        'yazılır', (tester) async {
      final league = leaguePortfolio(30, name: 'Uzun lig ' * 11);
      for (final onBand in [false, true]) {
        await pumpApp(
          tester,
          Align(
            alignment: Alignment.topCenter,
            child: PortfolioPicker(
              key: UniqueKey(),
              portfolios: [personal, league],
              selectedId: league.id,
              onBand: onBand,
              onChanged: (_) {},
            ),
          ),
          size: smallPhone,
          textScale: 1.3,
        );
        expect(tester.takeException(), isNull);
        expect(find.text('Devam ediyor').hitTestable(), findsOneWidget);
        await tester.tap(find.byType(PortfolioPicker));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final row = find.widgetWithText(MenuItemButton, league.name);
        expect(tester.getRect(row).width, 320);
        expect(
          find
              .descendant(of: row, matching: find.text('Devam ediyor'))
              .hitTestable(),
          findsOneWidget,
        );
      }
    });

    testWidgets('FR-TRD-13 listede olmayan seçim yerine "Portföy seç" yazar', (
      tester,
    ) async {
      await pumpApp(
        tester,
        PortfolioPicker(
          portfolios: const [personal],
          selectedId: null,
          onChanged: (_) {},
        ),
      );
      expect(find.text('Portföy seç'), findsOneWidget);
      expect(find.text('Kişisel portföy'), findsNothing);
    });
  });

  testWidgets('FR-PRT-04 kâr, zarar ve sıfırın yazımı ve rengi', (
    tester,
  ) async {
    final colors = AppTheme.light.extension<AppColors>()!;
    for (final (amount, percent, text, color) in [
      (840.0, 4.63, '+840,00 ₺ (+%4,63)', colors.profit),
      (-514.52, -1.2, '−514,52 ₺ (−%1,20)', colors.loss),
      (0.0, 0.0, '0,00 ₺ (%0,00)', null),
      (12.5, null, '+12,50 ₺', colors.profit),
    ]) {
      await pumpApp(tester, ProfitLossText(amount: amount, percent: percent));
      final widget = tester.widget<Text>(find.text(text));
      if (color != null) expect(widget.style!.color, color);
    }
  });

  testWidgets('NFR-MOB-01 iki uçlu satırda sığmayan tutar alta iner', (
    tester,
  ) async {
    Future<(Rect, Rect)> pumpRow(double textScale) async {
      await pumpApp(
        tester,
        const Align(
          alignment: Alignment.topLeft,
          child: SplitRow(left: Text('THYAO'), right: Text('99.999.999,99 ₺')),
        ),
        size: const Size(300, 640),
        textScale: textScale,
      );
      return (
        tester.getRect(find.text('THYAO')),
        tester.getRect(find.text('99.999.999,99 ₺')),
      );
    }

    final (left, right) = await pumpRow(1);
    expect(right.left, greaterThan(left.left));
    expect(right.center.dy, left.center.dy);
    final (bigLeft, bigRight) = await pumpRow(1.5);
    expect(bigRight.top, greaterThanOrEqualTo(bigLeft.bottom));
    expect(bigRight.right, 300);
  });
}
