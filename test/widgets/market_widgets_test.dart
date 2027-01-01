// P05 – Fiyat, varlık satırı, sekme, seçim listesi ve küçük widget testleri,
// P08 – satır menüsü ve "Pasif" rozeti, P15 – uzun fiyat
import 'package:borsalig_mobile/core/theme/app_theme.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/models/priced_instrument.dart';
import 'package:borsalig_mobile/widgets/app_tabs.dart';
import 'package:borsalig_mobile/widgets/info_row.dart';
import 'package:borsalig_mobile/widgets/instrument_row.dart';
import 'package:borsalig_mobile/widgets/price_text.dart';
import 'package:borsalig_mobile/widgets/select_menu.dart';
import 'package:borsalig_mobile/widgets/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump_app.dart';
import '../support/test_market_data.dart';

void main() {
  testWidgets('FR-MOB-15 yön renk, ok ve ekran okuyucuyla belli olur', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final colors = AppTheme.light.extension<AppColors>()!;
    for (final (direction, icon, color, spoken) in [
      (
        PriceDirection.up,
        Icons.arrow_upward,
        colors.profit,
        '318,40 lira, yükseldi',
      ),
      (
        PriceDirection.down,
        Icons.arrow_downward,
        colors.loss,
        '318,40 lira, düştü',
      ),
    ]) {
      await pumpApp(tester, PriceText(price: 318.4, direction: direction));
      expect(tester.widget<Text>(find.text('318,40')).style!.color, color);
      expect(tester.widget<Icon>(find.byIcon(icon)).color, color);
      expect(find.bySemanticsLabel(spoken), findsOneWidget);
    }

    await pumpApp(tester, const PriceText(price: 318.4));
    expect(find.byType(Icon), findsNothing);
    expect(find.bySemanticsLabel('318,40 lira'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('NFR-MOB-01 dar ekranda ad kısalır, sembol ve fiyat tam kalır', (
    tester,
  ) async {
    await pumpApp(
      tester,
      Column(
        children: [
          InstrumentRow(
            symbol: 'USDTRY',
            name: 'Çok uzun adlı bir varlık ' * 4,
            price: 95000,
            note: 'FX',
            direction: PriceDirection.up,
          ),
          // Backend'in izin verdiği en uzun sembol 20 karakterdir.
          InstrumentRow(symbol: 'W' * 20, name: 'Uzun', price: 43.1234),
        ],
      ),
      size: smallPhone,
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
    for (final text in ['USDTRY', '95.000,00', 'W' * 20, '43,1234']) {
      final rect = tester.getRect(find.text(text));
      expect(rect.left, greaterThanOrEqualTo(20), reason: text);
      expect(rect.right, lessThanOrEqualTo(340), reason: text);
    }
  });

  /// Dar ekranda, büyük yazıyla tek satır. Menülü satırda sağda menü vardır.
  Future<void> pumpRow(
    WidgetTester tester, {
    required String symbol,
    required double price,
    required PriceDirection direction,
    required bool withMenu,
  }) => pumpApp(
    tester,
    Align(
      alignment: Alignment.topCenter,
      child: InstrumentRow(
        symbol: symbol,
        name: 'Uzun adlı varlık ' * 6,
        price: price,
        direction: direction,
        trailing: withMenu
            ? IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert))
            : null,
      ),
    ),
    size: smallPhone,
    textScale: 1.3,
  );

  /// Fiyatın bitmesi gereken yer: satırın veya menünün soluna kalan boşluk.
  double priceEnd(WidgetTester tester, {required bool withMenu}) =>
      withMenu ? tester.getRect(find.byType(IconButton)).left - 4 : 360 - 20;

  for (final withMenu in [false, true]) {
    final kind = withMenu ? 'menülü' : 'menüsüz';

    testWidgets('NFR-MOB-01 $kind satırda çok uzun fiyat kesilmez, sağda '
        'küçülür', (tester) async {
      for (final direction in PriceDirection.values) {
        await pumpRow(
          tester,
          symbol: 'W' * 20,
          price: 9999999999.9999,
          direction: direction,
          withMenu: withMenu,
        );
        expect(tester.takeException(), isNull, reason: direction.name);
        final price = tester.getRect(find.byType(PriceText));
        expect(
          price.right,
          moreOrLessEquals(priceEnd(tester, withMenu: withMenu)),
          reason: direction.name,
        );
        expect(
          price.left,
          greaterThan(tester.getRect(find.text('W' * 20)).right),
          reason: direction.name,
        );
        expect(find.text('9.999.999.999,9999'), findsOneWidget);
      }
    });

    testWidgets('NFR-MOB-01 $kind satırda sığan fiyatın boyu ve yeri '
        'değişmez', (tester) async {
      for (final direction in PriceDirection.values) {
        await pumpApp(
          tester,
          Center(child: PriceText(price: 318.4, direction: direction)),
          size: smallPhone,
          textScale: 1.3,
        );
        final alone = tester.getSize(find.byType(PriceText));
        await pumpRow(
          tester,
          symbol: 'THYAO',
          price: 318.4,
          direction: direction,
          withMenu: withMenu,
        );
        final price = tester.getRect(find.byType(PriceText));
        expect(price.width, moreOrLessEquals(alone.width));
        expect(price.height, moreOrLessEquals(alone.height));
        expect(
          price.right,
          moreOrLessEquals(priceEnd(tester, withMenu: withMenu)),
        );
      }
    });
  }

  testWidgets('FR-MKT-02 varlık satırı tek cümle okunur ve dokunulur', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await pumpApp(
      tester,
      InstrumentRow(
        symbol: thyao.symbol,
        name: thyao.name,
        price: thyao.currentPrice,
        note: thyao.marketCode,
        onTap: () => taps++,
      ),
    );
    expect(tester.getSemantics(find.text('THYAO')).label.split('\n'), [
      'THYAO',
      'Türk Hava Yolları',
      'BIST',
      '318,40 lira',
    ]);
    await tester.tap(find.text('THYAO'));
    expect(taps, 1);
    semantics.dispose();
  });

  testWidgets('FR-WCH-02 pasif varlık rozetli okunur, menü satırdan ayrıdır', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    var menuTaps = 0;
    await pumpApp(
      tester,
      Align(
        alignment: Alignment.topCenter,
        child: InstrumentRow(
          symbol: 'BTC',
          name: 'Bitcoin',
          price: 95000.1234,
          isPassive: true,
          onTap: () => taps++,
          trailing: IconButton(
            tooltip: 'BTC seçenekleri',
            onPressed: () => menuTaps++,
            icon: const Icon(Icons.more_vert),
          ),
        ),
      ),
      size: smallPhone,
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
    // Menü, satırın okunan cümlesine karışmaz.
    expect(tester.getSemantics(find.text('BTC')).label.split('\n'), [
      'BTC',
      'Bitcoin',
      'Pasif',
      '95.000,1234 lira',
    ]);
    await tester.tap(find.byTooltip('BTC seçenekleri'));
    expect((taps, menuTaps), (0, 1));
    await tester.tap(find.text('BTC'));
    expect((taps, menuTaps), (1, 1));
    semantics.dispose();
  });

  testWidgets('FR-MKT-05 sekmeler eşit genişliktedir, seçili olan bildirilir', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    const labels = ['Son 60 kayıt', 'Son 240 kayıt', 'Son 1.000 kayıt'];
    var selected = 0;
    for (final onBand in [false, true]) {
      await pumpApp(
        tester,
        AppTabs(
          labels: labels,
          selected: 1,
          onBand: onBand,
          onChanged: (index) => selected = index,
        ),
      );
      final widths = {
        for (final element in find.byType(InkWell).evaluate())
          element.size!.width.round(),
      };
      expect(widths, {130});
      expect(
        tester.getSemantics(find.text(labels[1])),
        isSemantics(isSelected: true, isButton: true),
      );
      expect(
        tester.getSemantics(find.text(labels[0])),
        isSemantics(isSelected: false, isButton: true),
      );
      await tester.tap(find.text(labels[2]));
      expect(selected, 2);
      selected = 0;
    }

    // Büyük yazıda metin kesilmez, şerit yatay kayar.
    await pumpApp(
      tester,
      AppTabs(labels: labels, selected: 0, onChanged: (_) {}),
      size: smallPhone,
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text(labels[2]));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text(labels[2])).right, lessThanOrEqualTo(360));
    semantics.dispose();
  });

  testWidgets('FR-MKT-03 seçim listesinde "hepsi" de seçilebilir', (
    tester,
  ) async {
    final chosen = <int?>[];
    await pumpApp(
      tester,
      Align(
        alignment: Alignment.topCenter,
        child: SelectMenu<int?>(
          label: 'Sektör',
          options: [
            const SelectOption(null, 'Tüm sektörler'),
            for (var i = 0; i < 20; i++) SelectOption(i, 'Sektör $i'),
          ],
          selected: 3,
          onChanged: chosen.add,
        ),
      ),
    );
    expect(find.text('Sektör 3'), findsOneWidget);
    expect(find.text('Tüm sektörler'), findsNothing);

    await tester.tap(find.text('Sektör 3'));
    await tester.pumpAndSettle();
    final item = tester.getRect(find.byType(MenuItemButton).first);
    expect((item.left, item.right), (20, 370));
    await tester.tap(find.text('Tüm sektörler'));
    await tester.pumpAndSettle();
    expect(chosen, [null]);
    expect(find.text('Tüm sektörler'), findsNothing);

    // Uzun listenin sonuna kaydırarak ulaşılır.
    await tester.tap(find.text('Sektör 3'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sektör 19'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sektör 19'));
    await tester.pumpAndSettle();
    expect(chosen, [null, 19]);
  });

  testWidgets('NFR-MOB-01 bilgi satırı ve rozet büyük yazıda taşmaz', (
    tester,
  ) async {
    await pumpApp(
      tester,
      Column(
        children: [
          InfoRow(label: 'Sektör', value: 'Uzun sektör adı ' * 6),
          for (final tone in BadgeTone.values)
            StatusBadge(label: tone.name, tone: tone),
        ],
      ),
      size: smallPhone,
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(StatusBadge), findsNWidgets(4));
  });
}
