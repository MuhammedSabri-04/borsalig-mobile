// P06 – Emir sonucu ekranı testleri
import 'dart:async';

import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/providers/portfolio_providers.dart';
import 'package:borsalig_mobile/screens/markets/instrument_detail_screen.dart';
import 'package:borsalig_mobile/screens/portfolio/portfolio_screen.dart';
import 'package:borsalig_mobile/screens/trading/order_result_screen.dart';
import 'package:borsalig_mobile/screens/trading/orders_screen.dart';
import 'package:borsalig_mobile/widgets/info_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/pump_app.dart';
import '../../support/pump_session.dart';
import '../../support/test_portfolio_data.dart';

void main() {
  Future<Map<String, String>> rows(WidgetTester tester, Order order) async {
    await pumpApp(
      tester,
      OrderResultScreen(
        key: UniqueKey(),
        outcome: OrderOutcome(order: order, portfolioName: 'Kampüs Ligi'),
      ),
    );
    return {
      for (final row in tester.widgetList<InfoRow>(find.byType(InfoRow)))
        row.label: row.value,
    };
  }

  testWidgets('FR-TRD-02 gerçekleşen alımın bütün değerleri cevaptandır', (
    tester,
  ) async {
    // 10 × 318,4 × 0,002 = 6,368. Cevap başka olsa da cevap yazılır.
    expect(await rows(tester, order(1, commission: 7.11)), {
      'Fiyat': '318,40 ₺',
      'Komisyon': '7,11 ₺',
      'Portföy': 'Kampüs Ligi',
      'Gerçekleşme': '24.12.2026 14:31',
    });
    expect(find.text('Emir gerçekleşti'), findsOneWidget);
    expect(find.text('10 adet THYAO aldın.'), findsOneWidget);
  });

  testWidgets('FR-TRD-03 satışın sonucunda komisyon yazar', (tester) async {
    final values = await rows(
      tester,
      order(1, side: OrderSide.sell, quantity: 1250, commission: 1234.5),
    );
    expect(values['Komisyon'], '1.234,50 ₺');
    expect(find.text('1.250 adet THYAO sattın.'), findsOneWidget);
  });

  testWidgets('FR-TRD-10 kuyruğa alınan emirde bloke tutar veya adet', (
    tester,
  ) async {
    expect(await rows(tester, order(1, status: OrderStatus.pending)), {
      'Emir': 'Alım, 10 adet THYAO',
      'Bloke tutar': '1.847,85 ₺',
      'Portföy': 'Kampüs Ligi',
      'Verilme': '24.12.2026 14:05',
    });
    expect(find.text('Emrin kuyruğa alındı'), findsOneWidget);
    expect(
      find.text('Piyasa açılınca açılış fiyatından gerçekleşecek.'),
      findsOneWidget,
    );

    final sell = await rows(
      tester,
      order(1, status: OrderStatus.pending, side: OrderSide.sell),
    );
    expect(sell['Emir'], 'Satım, 10 adet THYAO');
    expect(sell['Bloke adet'], '10 adet');
    expect(sell, isNot(contains('Bloke tutar')));
  });

  group('Sayfa geçişleri', () {
    /// THYAO detayından alım yapılmış, sonuç sayfası açık.
    Future<void> buy(WidgetTester tester) async {
      final container = await pumpSession(
        tester,
        FakeAuthRepository(),
        savedToken: 'token-1',
        overrides: FakeBackend().overrides,
      );
      unawaited(container.read(routerProvider).push(Routes.instrument(1)));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Al'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Emri gönder'));
      await tester.pumpAndSettle();
      expect(find.byType(OrderResultScreen), findsOneWidget);
      expect(container.read(selectedPortfolioIdProvider), personal.id);
    }

    testWidgets('FR-TRD-02 geri tuşu forma değil varlık detayına döner', (
      tester,
    ) async {
      await buy(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(InstrumentDetailScreen), findsOneWidget);
      expect(find.text('Emri gönder'), findsNothing);
    });

    testWidgets('FR-TRD-02 "Portföye git" Portföy sekmesini açar', (
      tester,
    ) async {
      await buy(tester);
      await tester.tap(find.text('Portföye git'));
      await tester.pumpAndSettle();
      expect(find.byType(PortfolioScreen), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('FR-TRD-18 "Emirlerim" yeni emri gösterir', (tester) async {
      await buy(tester);
      await tester.tap(find.text('Emirlerim'));
      await tester.pumpAndSettle();
      expect(find.byType(OrdersScreen), findsOneWidget);
      expect(find.text('Gerçekleşti'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(InstrumentDetailScreen), findsOneWidget);
    });
  });
}
