// P06 – Emirlerim ekranı testleri
import 'dart:async';

import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/providers/portfolio_providers.dart';
import 'package:borsalig_mobile/screens/trading/order_row.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/portfolio_picker.dart';
import 'package:borsalig_mobile/widgets/refresh_bar.dart';
import 'package:borsalig_mobile/widgets/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/pump_session.dart';
import '../../support/test_portfolio_data.dart';
import '../../support/test_users.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');

void main() {
  late FakeBackend backend;

  setUp(() {
    backend = FakeBackend();
    backend.portfolios.portfolios = [personal, campusLeague];
    backend.orders.orders = [
      order(5, symbol: 'ASELS', status: OrderStatus.pending),
      order(
        4,
        symbol: 'GARAN',
        status: OrderStatus.pending,
        side: OrderSide.sell,
        quantity: 1500,
      ),
      order(3),
      order(2, symbol: 'AKBNK', status: OrderStatus.rejected),
      order(1, symbol: 'EREGL', status: OrderStatus.cancelled),
    ];
  });

  Future<ProviderContainer> open(
    WidgetTester tester, {
    User user = investor,
    String route = Routes.orders,
    bool settle = true,
  }) async {
    final container = await pumpSession(
      tester,
      FakeAuthRepository(user: user),
      savedToken: 'token-1',
      overrides: backend.overrides,
    );
    unawaited(container.read(routerProvider).push(route));
    settle ? await tester.pumpAndSettle() : await tester.pump();
    return container;
  }

  Finder rowOf(String symbol) => find.byWidgetPredicate(
    (widget) => widget is OrderRow && widget.order.symbol == symbol,
  );

  List<String> textsOf(WidgetTester tester, String symbol) => [
    for (final text in tester.widgetList<Text>(
      find.descendant(of: rowOf(symbol), matching: find.byType(Text)),
    ))
      text.data ?? text.textSpan!.toPlainText(),
  ];

  Finder filter(String label) => find.widgetWithText(OutlinedButton, label);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder cancelOf(String symbol) =>
      find.descendant(of: rowOf(symbol), matching: find.text('İptal et'));

  /// "İptal et"e basar ve onaylar.
  Future<void> cancel(WidgetTester tester, String symbol) async {
    await tap(tester, cancelOf(symbol));
    await tap(tester, find.text('Emri iptal et'));
  }

  group('Emirler', () {
    testWidgets('FR-TRD-18 dört durumun satırı', (tester) async {
      await open(tester);
      expect(textsOf(tester, 'THYAO'), [
        'THYAO  Alım, 10 adet',
        'Gerçekleşti',
        '318,40 ₺, komisyon 6,37 ₺',
        '24.12.2026 14:05',
        'Gerçekleşme 24.12.2026 14:31',
      ]);
      expect(textsOf(tester, 'AKBNK'), [
        'AKBNK  Alım, 10 adet',
        'Reddedildi',
        'Yetersiz bakiye',
        '24.12.2026 14:05',
      ]);
      expect(textsOf(tester, 'EREGL'), [
        'EREGL  Alım, 10 adet',
        'İptal edildi',
        '24.12.2026 14:05',
      ]);
      final tones = [
        for (final badge in tester.widgetList<StatusBadge>(
          find.byType(StatusBadge),
        ))
          badge.tone,
      ];
      expect(tones, [
        BadgeTone.yellow,
        BadgeTone.yellow,
        BadgeTone.green,
        BadgeTone.red,
        BadgeTone.gray,
      ]);
    });

    testWidgets('FR-TRD-25 bekleyen alımda bloke tutar, satışta bloke adet', (
      tester,
    ) async {
      await open(tester);
      expect(textsOf(tester, 'ASELS'), [
        'ASELS  Alım, 10 adet',
        'Bekliyor',
        'Bloke 1.847,85 ₺',
        '24.12.2026 14:05',
        'İptal et',
      ]);
      expect(textsOf(tester, 'GARAN'), contains('Bloke 1.500 adet'));
      expect(textsOf(tester, 'GARAN'), contains('GARAN  Satım, 1.500 adet'));
    });

    testWidgets('FR-TRD-18 süzgeç status gönderir, "Tümü" göndermez', (
      tester,
    ) async {
      await open(tester);
      for (final (label, status, count) in [
        ('Bekleyen', OrderStatus.pending, 2),
        ('Gerçekleşen', OrderStatus.filled, 1),
        ('Reddedilen', OrderStatus.rejected, 1),
        ('İptal', OrderStatus.cancelled, 1),
        ('Tümü', null, 5),
      ]) {
        await tap(tester, filter(label));
        final request = backend.orders.listRequests.last;
        expect((request.portfolioId, request.status), (20, status));
        expect(find.byType(OrderRow), findsNWidgets(count), reason: label);
      }
    });

    testWidgets('FR-TRD-18 boş durumlar, süzgeçten "Tüm emirleri göster"', (
      tester,
    ) async {
      backend.orders.orders = [order(1)];
      await open(tester);
      await tap(tester, filter('Reddedilen'));
      expect(find.text('Bu durumda emir yok'), findsOneWidget);
      await tap(tester, find.text('Tüm emirleri göster'));
      expect(find.byType(OrderRow), findsOneWidget);

      backend.orders.orders = [];
      await open(tester);
      expect(find.text('Bu portföyde henüz emir yok'), findsOneWidget);
      expect(
        find.text("Piyasalar'dan bir varlık seçip emir verebilirsin."),
        findsOneWidget,
      );
      expect(find.text('Tüm emirleri göster'), findsNothing);
    });

    testWidgets('FR-MOB-14 liste kaydırılınca sonraki sayfa gelir', (
      tester,
    ) async {
      backend.orders.orders = manyOrders(45);
      await open(tester);
      expect(backend.orders.listRequests.map((r) => r.page), [0]);
      await tester.scrollUntilVisible(
        rowOf('V1'),
        400,
        scrollable: find
            .descendant(
              of: find.byType(CustomScrollView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(backend.orders.listRequests.map((r) => r.page), [0, 1, 2]);
    });

    testWidgets('NFR-MOB-02 yükleme, hata, Tekrar dene ve elle yenileme', (
      tester,
    ) async {
      backend.portfolios.gate = Completer();
      await open(tester, settle: false);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(LoadingView), findsOneWidget);
      backend.portfolios
        ..gate!.complete()
        ..gate = null
        ..error = _offline;

      await open(tester);
      expect(find.byType(ErrorView), findsOneWidget);
      backend.portfolios.error = null;
      backend.orders.error = _offline;
      await tap(tester, find.text('Tekrar dene'));
      expect(find.byType(ErrorView), findsOneWidget, reason: 'emirler');
      expect(find.byType(PortfolioPicker), findsOneWidget);
      backend.orders.error = null;
      await tap(tester, find.text('Tekrar dene'));
      expect(find.byType(OrderRow), findsNWidgets(5));

      final gate = backend.orders.gate = Completer<void>();
      await tester.fling(rowOf('GARAN'), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(RefreshBar, 'Emirler yenileniyor'),
        findsOneWidget,
      );
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(RefreshBar), findsNothing);
      expect(backend.orders.listRequests.last.page, 0);
    });

    testWidgets('FR-MOB-10 Emirlerim kendiliğinden yenilenmez', (tester) async {
      await open(tester);
      await tester.pump(const Duration(minutes: 2));
      expect(backend.orders.listRequests, hasLength(1));
    });

    testWidgets('FR-PRT-02 portföy seçimi listeyi ve oturumu değiştirir', (
      tester,
    ) async {
      final container = await open(tester);
      await tester.tap(find.byType(PortfolioPicker));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(MenuItemButton, 'Kampüs Ligi'));
      await tester.pumpAndSettle();
      expect(backend.orders.listRequests.last.portfolioId, campusLeague.id);
      expect(container.read(selectedPortfolioIdProvider), campusLeague.id);
      expect(find.byType(OrderRow), findsNothing);
    });
  });

  group('İptal', () {
    testWidgets('FR-TRD-22 onaydan sonra satır yerinde değişir', (
      tester,
    ) async {
      await open(tester);
      await tap(tester, cancelOf('ASELS'));
      expect(find.text('Emir iptal edilsin mi?'), findsOneWidget);
      expect(
        find.text('Emir iptal edilir, bloke tutar serbest kalır.'),
        findsOneWidget,
      );
      await tap(tester, find.text('Vazgeç'));
      expect(backend.orders.cancelled, isEmpty);

      await cancel(tester, 'ASELS');
      expect(backend.orders.cancelled, [5]);
      expect(textsOf(tester, 'ASELS'), [
        'ASELS  Alım, 10 adet',
        'İptal edildi',
        '24.12.2026 14:05',
      ]);
      expect(find.widgetWithText(SnackBar, 'İptal edildi'), findsOneWidget);
      expect(backend.orders.listRequests, hasLength(1));
    });

    testWidgets('FR-TRD-22 satışın onayında adet yazar', (tester) async {
      await open(tester);
      await tap(tester, cancelOf('GARAN'));
      expect(
        find.text('Emir iptal edilir, bloke adet serbest kalır.'),
        findsOneWidget,
      );
    });

    testWidgets('FR-TRD-22 "Bekleyen" süzgecinde iptal edilen satır kalkar', (
      tester,
    ) async {
      await open(tester);
      await tap(tester, filter('Bekleyen'));
      await cancel(tester, 'ASELS');
      expect(rowOf('ASELS'), findsNothing);
      expect(rowOf('GARAN'), findsOneWidget);
    });

    testWidgets('FR-TRD-22 iptal sürerken buton kilitlidir', (tester) async {
      await open(tester);
      final gate = backend.orders.gate = Completer<void>();
      await cancel(tester, 'ASELS');
      await tester.tap(cancelOf('ASELS'));
      await tester.pumpAndSettle();
      expect(find.text('Emir iptal edilsin mi?'), findsNothing);
      gate.complete();
      await tester.pumpAndSettle();
      expect(backend.orders.cancelled, [5]);
    });

    testWidgets('FR-TRD-23 "İptal et" sadece bekleyen emirdedir', (
      tester,
    ) async {
      await open(tester);
      for (final symbol in ['THYAO', 'AKBNK', 'EREGL']) {
        expect(cancelOf(symbol), findsNothing, reason: symbol);
      }
      expect(find.text('İptal et'), findsNWidgets(2));
    });

    testWidgets('FR-TRD-23 emir bu arada gerçekleştiyse mesaj ve yeni liste', (
      tester,
    ) async {
      for (final (status, message) in [
        (422, 'Sadece bekleyen emir iptal edilebilir'),
        (409, 'Kayıt çakışması'),
      ]) {
        backend.orders
          ..orders = [order(5, symbol: 'ASELS', status: OrderStatus.pending)]
          ..cancelError = ApiException(status: status, message: message);
        await open(tester);
        backend.orders.orders = [order(5, symbol: 'ASELS')];
        await cancel(tester, 'ASELS');
        expect(find.widgetWithText(SnackBar, message), findsOneWidget);
        expect(textsOf(tester, 'ASELS'), contains('Gerçekleşti'));
        expect(cancelOf('ASELS'), findsNothing);
      }
    });

    testWidgets('FR-TRD-22 iptal yetkisi yoksa buton yoktur', (tester) async {
      await open(
        tester,
        user: const User(
          id: 14,
          email: 'okur@example.com',
          displayName: 'Okur',
          roleCode: 'X',
          permissions: {Permissions.portfolioRead},
        ),
      );
      expect(find.byType(OrderRow), findsNWidgets(5));
      expect(find.text('İptal et'), findsNothing);
    });

    testWidgets('FR-TRD-26 iptalden sonra portföy yeniden okunur', (
      tester,
    ) async {
      final container = await open(tester);
      container.listen(portfolioProvider(personal.id), (_, _) {});
      await tester.pumpAndSettle();
      final before = backend.portfolios.detailRequests.length;
      await cancel(tester, 'GARAN');
      expect(backend.portfolios.detailRequests, hasLength(before + 1));
    });
  });

  group('İşlemler', () {
    testWidgets('FR-PRT-07 işlem satırı: fiyat, komisyon ve zaman', (
      tester,
    ) async {
      backend.portfolios.trades = [
        trade(2),
        trade(1, symbol: 'THYAO', side: OrderSide.sell, quantity: 1200),
      ];
      await open(tester);
      await tap(tester, find.text('İşlemler'));
      expect(find.text('ETH  Alım, 5 adet'), findsOneWidget);
      expect(find.text('THYAO  Satım, 1.200 adet'), findsOneWidget);
      expect(find.text('24.12.2026 14:31'), findsNWidgets(2));
      expect(find.text('3.460,00 ₺'), findsNWidgets(2));
      expect(find.text('Komisyon 17,30 ₺'), findsNWidgets(2));
      expect(filter('Bekleyen'), findsNothing, reason: 'durum süzgeci yok');
    });

    testWidgets('FR-PRT-07 işlem yokken açıklama', (tester) async {
      await open(tester, route: Routes.trades);
      expect(find.text('Henüz gerçekleşen işlem yok'), findsOneWidget);
      expect(
        find.text('Gerçekleşen alım ve satımların burada listelenir.'),
        findsOneWidget,
      );
      expect(backend.orders.listRequests, isEmpty);
    });

    testWidgets('FR-MOB-14 işlemlerde sonraki sayfa gelir', (tester) async {
      backend.portfolios.trades = manyTrades(25);
      await open(tester, route: Routes.trades);
      await tester.scrollUntilVisible(
        find.text('V1  Alım, 5 adet'),
        400,
        scrollable: find
            .descendant(
              of: find.byType(CustomScrollView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(backend.portfolios.tradeRequests.map((r) => r.page), [0, 1]);
    });
  });
}
