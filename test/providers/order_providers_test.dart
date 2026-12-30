// P06 – Emir ve portföy provider testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/login_request.dart';
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/models/order_request.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/providers/order_providers.dart';
import 'package:borsalig_mobile/providers/portfolio_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_order_repository.dart';
import '../support/fake_portfolio_repository.dart';
import '../support/fake_settings_storage.dart';
import '../support/test_portfolio_data.dart';
import '../support/test_users.dart';

const _rejected = ApiException(status: 422, message: 'Yetersiz bakiye');
const _notPending = ApiException(
  status: 422,
  message: 'Sadece bekleyen emir iptal edilebilir',
);

const _request = OrderRequest(
  portfolioId: 20,
  instrumentId: 1,
  side: OrderSide.buy,
  quantity: 10,
);

void main() {
  late FakeAuthRepository auth;
  late FakeOrderRepository orders;
  late FakePortfolioRepository portfolios;
  late ProviderContainer container;

  setUp(() {
    auth = FakeAuthRepository();
    orders = FakeOrderRepository();
    portfolios = FakePortfolioRepository(
      portfolios: [personal, campusLeague, pendingLeague],
    );
  });

  /// Oturum açıkken [body]'yi çalıştırır, bitince provider'ları kapatır.
  void providerTest(
    String name,
    Future<void> Function(WidgetTester tester) body,
  ) => testWidgets(name, (tester) async {
    FlutterSecureStorage.setMockInitialValues({'auth_token': 'token-1'});
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        settingsStorageProvider.overrideWithValue(
          FakeSettingsStorage(refreshSeconds: 5),
        ),
        authRepositoryProvider.overrideWithValue(auth),
        orderRepositoryProvider.overrideWithValue(orders),
        portfolioRepositoryProvider.overrideWithValue(portfolios),
      ],
    )..listen(currentUserProvider, (_, _) {});
    try {
      await tester.pump(Duration.zero);
      await tester.pump(Duration.zero);
      expect(container.read(currentUserProvider), investor);
      await body(tester);
    } finally {
      container.dispose();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    }
  });

  Future<void> settle(WidgetTester tester) async {
    await tester.pump(Duration.zero);
    await tester.pump(Duration.zero);
  }

  String? selected() => container.read(selectedPortfolioProvider)?.name;

  void select(int id) =>
      container.read(selectedPortfolioIdProvider.notifier).select(id);

  group('Seçili portföy', () {
    providerTest('FR-PRT-02 başlangıçta kişisel portföy seçilidir', (
      tester,
    ) async {
      portfolios.portfolios = [campusLeague, personal];
      container.listen(selectedPortfolioProvider, (_, _) {});
      expect(selected(), isNull);
      await settle(tester);
      expect(selected(), 'Kişisel portföy');
    });

    providerTest('FR-PRT-02 seçim ekran kapanıp açılınca hatırlanır', (
      tester,
    ) async {
      final screen = container.listen(selectedPortfolioProvider, (_, _) {});
      await settle(tester);
      select(campusLeague.id);
      await settle(tester);
      expect(selected(), 'Kampüs Ligi');

      screen.close();
      await settle(tester);
      container.listen(selectedPortfolioProvider, (_, _) {});
      await settle(tester);
      expect(selected(), 'Kampüs Ligi');
      expect(portfolios.listRequests, 2);
    });

    providerTest('FR-PRT-02 listeden düşen portföyün yerine kişisel geçer', (
      tester,
    ) async {
      container.listen(selectedPortfolioProvider, (_, _) {});
      await settle(tester);
      select(campusLeague.id);
      await settle(tester);

      portfolios.remove(campusLeague.id);
      await tester.pump(const Duration(seconds: 60));
      expect(selected(), 'Kişisel portföy');
    });

    providerTest('FR-MOB-07 kullanıcı değişince seçim sıfırlanır', (
      tester,
    ) async {
      container.listen(selectedPortfolioIdProvider, (_, _) {});
      select(campusLeague.id);
      // Aynı kullanıcının yetkileri yenilenince seçim kalır.
      await container.read(authProvider.notifier).refreshUser();
      await settle(tester);
      expect(container.read(selectedPortfolioIdProvider), campusLeague.id);

      await container.read(authProvider.notifier).logout();
      auth
        ..user = viewer
        ..token = 'token-2';
      await container
          .read(authProvider.notifier)
          .login(const LoginRequest(email: 'c@example.com', password: 'sifre'));
      await settle(tester);
      expect(container.read(selectedPortfolioIdProvider), isNull);
    });
  });

  group('Portföyün yenilenmesi', () {
    providerTest('FR-MOB-10 portföy ayardaki aralıkla, liste 60 saniyede '
        'yenilenir', (tester) async {
      container
        ..listen(portfoliosProvider, (_, _) {})
        ..listen(portfolioProvider(personal.id), (_, _) {});
      await settle(tester);
      expect(portfolios.detailRequests, [20]);

      portfolios.details[20] = portfolio(20, totalValue: 101000);
      await tester.pump(const Duration(seconds: 5));
      expect(portfolios.detailRequests, hasLength(2));
      expect(
        container.read(portfolioProvider(20)).requireValue.totalValue,
        101000,
      );
      expect(portfolios.listRequests, 1);
      await tester.pump(const Duration(seconds: 55));
      expect(portfolios.listRequests, 2);
    });

    providerTest('FR-MOB-10 ekran görünmezken portföy ve listesi okunmaz', (
      tester,
    ) async {
      final list = container.listen(selectedPortfolioProvider, (_, _) {});
      final detail = container.listen(portfolioProvider(20), (_, _) {});
      await settle(tester);
      list.pause();
      detail.pause();
      await tester.pump(const Duration(minutes: 5));
      expect(portfolios.listRequests, 1);
      expect(portfolios.detailRequests, hasLength(1));
    });

    providerTest('FR-LGE-21 silinen portföy 404 verince liste yenilenir', (
      tester,
    ) async {
      container
        ..listen(selectedPortfolioProvider, (_, _) {})
        ..listen(portfolioProvider(campusLeague.id), (_, _) {});
      select(campusLeague.id);
      await settle(tester);

      portfolios.remove(campusLeague.id);
      await tester.pump(const Duration(seconds: 5));
      await settle(tester);
      expect(portfolios.listRequests, 2);
      expect(selected(), 'Kişisel portföy');
      expect(container.read(messageProvider)?.text, 'Portföy bulunamadı');

      // Artık olmayan portföy yeniden istenmez.
      final before = portfolios.detailRequests.length;
      await tester.pump(const Duration(seconds: 30));
      expect(portfolios.detailRequests, hasLength(before));
    });
  });

  group('Emir gönderme', () {
    Future<void> openAll(WidgetTester tester) async {
      container
        ..listen(portfoliosProvider, (_, _) {})
        ..listen(portfolioProvider(20), (_, _) {})
        ..listen(ordersProvider((portfolioId: 20, status: null)), (_, _) {})
        ..listen(tradesProvider(20), (_, _) {});
      await settle(tester);
    }

    List<int> requestCounts() => [
      portfolios.listRequests,
      portfolios.detailRequests.length,
      orders.listRequests.length,
      portfolios.tradeRequests.length,
    ];

    providerTest('FR-TRD-02 emirden sonra portföy, emirler ve işlemler '
        'yenilenir', (tester) async {
      await openAll(tester);
      expect(requestCounts(), [1, 1, 1, 1]);
      final order = await container.read(orderActionsProvider).create(_request);
      expect(order.status, OrderStatus.filled);
      expect(orders.created, hasLength(1));
      await settle(tester);
      expect(requestCounts(), [2, 2, 2, 2]);
      expect(
        container
            .read(ordersProvider((portfolioId: 20, status: null)))
            .requireValue
            .items
            .single
            .id,
        order.id,
      );
    });

    providerTest('FR-TRD-01 reddedilen emirden sonra da hepsi yenilenir', (
      tester,
    ) async {
      await openAll(tester);
      orders.createError = _rejected;
      await expectLater(
        container.read(orderActionsProvider).create(_request),
        throwsA(_rejected),
      );
      await settle(tester);
      expect(requestCounts(), [2, 2, 2, 2]);
    });

    providerTest('FR-TRD-02 cevabı gelmeyen emir yinelenmez', (tester) async {
      orders.createError = const ApiException(message: 'Sunucuya ulaşılamadı');
      await expectLater(
        container.read(orderActionsProvider).create(_request),
        throwsA(isA<ApiException>()),
      );
      await tester.pump(const Duration(minutes: 1));
      expect(orders.created, hasLength(1));
    });
  });

  group('Emir iptali', () {
    List<(int, OrderStatus?)> rows(OrderFilter filter) => [
      for (final order
          in container.read(ordersProvider(filter)).requireValue.items)
        (order.id, order.status),
    ];

    const all = (portfolioId: 20, status: null);
    const pending = (portfolioId: 20, status: OrderStatus.pending);

    setUp(() {
      orders.orders = [
        order(3),
        order(2, status: .pending),
        order(1, status: .pending),
      ];
    });

    providerTest('FR-TRD-22 iptal edilen satır yerinde değişir', (
      tester,
    ) async {
      container
        ..listen(ordersProvider(all), (_, _) {})
        ..listen(portfolioProvider(20), (_, _) {});
      await settle(tester);
      await container.read(ordersProvider(all).notifier).cancel(2);
      await settle(tester);
      expect(rows(all), [
        (3, OrderStatus.filled),
        (2, OrderStatus.cancelled),
        (1, OrderStatus.pending),
      ]);
      expect(orders.listRequests, hasLength(1));
      expect(portfolios.detailRequests, hasLength(2));
    });

    providerTest('FR-TRD-22 "Bekleyen" süzgecinde iptal edilen satır kalkar', (
      tester,
    ) async {
      container.listen(ordersProvider(pending), (_, _) {});
      await settle(tester);
      await container.read(ordersProvider(pending).notifier).cancel(2);
      await settle(tester);
      expect(rows(pending), [(1, OrderStatus.pending)]);
      expect(orders.listRequests, hasLength(2));
    });

    providerTest('FR-TRD-23 gerçekleşmiş emrin iptali reddedilince liste '
        'yenilenir', (tester) async {
      container.listen(ordersProvider(all), (_, _) {});
      await settle(tester);
      orders
        ..orders = [order(3), order(2), order(1, status: .pending)]
        ..cancelError = _notPending;
      await expectLater(
        container.read(ordersProvider(all).notifier).cancel(2),
        throwsA(_notPending),
      );
      await settle(tester);
      expect(rows(all)[1], (2, OrderStatus.filled));
    });

    providerTest('FR-TRD-22 ekran kapanınca gelen iptal cevabı hata vermez', (
      tester,
    ) async {
      final screen = container.listen(ordersProvider(all), (_, _) {});
      await settle(tester);
      final gate = orders.gate = Completer<void>();
      final cancelling = container.read(ordersProvider(all).notifier).cancel(2);
      screen.close();
      await settle(tester);
      gate.complete();
      await cancelling;
      expect(orders.cancelled, [2]);
    });
  });
}
