// P06 – Emir ver ekranı testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/providers/order_providers.dart';
import 'package:borsalig_mobile/providers/portfolio_providers.dart';
import 'package:borsalig_mobile/repositories/impl/order_repository_impl.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/screens/trading/order_result_screen.dart';
import 'package:borsalig_mobile/screens/trading/order_screen.dart';
import 'package:borsalig_mobile/screens/trading/orders_screen.dart';
import 'package:borsalig_mobile/services/api_client.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/portfolio_picker.dart';
import 'package:borsalig_mobile/widgets/submit_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/fake_settings_storage.dart';
import '../../support/pump_session.dart';
import '../../support/test_market_data.dart';
import '../../support/test_portfolio_data.dart';
import '../../support/test_users.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');
const _ordersLink = "Emirlerim'de gör";
const _uncertain =
    'Sunucudan cevap gelmedi, emrin alınmış olabilir. Yeniden göndermeden '
    "önce Emirlerim'e bak.";

void main() {
  late FakeBackend backend;

  setUp(() {
    backend = FakeBackend();
    backend.portfolios.portfolios = [personal, campusLeague];
  });

  /// Bütün uygulama, THYAO'nun emir formu açık.
  Future<ProviderContainer> open(
    WidgetTester tester, {
    OrderSide side = OrderSide.buy,
    FakeAuthRepository? auth,
    bool developerMode = false,
    int? selectedPortfolio,
    List<Override>? overrides,
    bool settle = true,
  }) async {
    final container = await pumpSession(
      tester,
      auth ?? FakeAuthRepository(),
      savedToken: 'token-1',
      settings: FakeSettingsStorage(developerMode: developerMode),
      overrides: overrides ?? backend.overrides,
    );
    if (selectedPortfolio != null) {
      container
          .read(selectedPortfolioIdProvider.notifier)
          .select(selectedPortfolio);
    }
    unawaited(container.read(routerProvider).push(Routes.order(1, side)));
    settle ? await tester.pumpAndSettle() : await tester.pump();
    return container;
  }

  String quantity(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).controller!.text;

  Future<void> enter(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> send(WidgetTester tester) => tap(tester, 'Emri gönder');

  Finder picked(String name) => find.descendant(
    of: find.byType(PortfolioPicker),
    matching: find.text(name),
  );

  Future<void> pick(WidgetTester tester, String name) async {
    await tester.tap(find.byType(PortfolioPicker));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, name));
    await tester.pumpAndSettle();
  }

  group('Formun açılışı', () {
    testWidgets('FR-TRD-01 alım formunda fiyat, nakit ve yaklaşık tutar', (
      tester,
    ) async {
      await open(tester);
      expect(find.text('THYAO emri'), findsOneWidget);
      expect(find.text('Son fiyat 318,40 ₺'), findsOneWidget);
      expect(find.text('BIST açık'), findsOneWidget);
      expect(picked('Kişisel portföy'), findsOneWidget);
      expect(quantity(tester), '1');
      expect(find.text('Kullanılabilir nakit: 16.194,67 ₺'), findsOneWidget);
      expect(find.text('Tümünü sat'), findsNothing);

      await enter(tester, '10');
      expect(find.text('3.184,00 ₺'), findsOneWidget);
      expect(find.byType(InfoBox), findsNothing, reason: 'piyasa açık');
    });

    testWidgets('FR-TRD-03 yaklaşık tutar komisyonu katmaz, oranını yazar', (
      tester,
    ) async {
      await open(tester);
      expect(
        find.text('Son fiyatla, komisyon hariç. BIST komisyonu binde 2.'),
        findsOneWidget,
      );
    });

    testWidgets('NFR-MOB-02 yüklenirken gösterge, hatada Tekrar dene', (
      tester,
    ) async {
      backend.portfolios.gate = Completer();
      await open(tester, settle: false);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(LoadingView), findsOneWidget);
      backend.portfolios.gate!.complete();
      backend.portfolios.gate = null;
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);

      for (final (name, setError) in [
        (
          'portföyler',
          (ApiException? error) => backend.portfolios.error = error,
        ),
        ('piyasalar', (ApiException? error) => backend.markets.error = error),
        ('varlık', (ApiException? error) => backend.instruments.error = error),
      ]) {
        setError(_offline);
        await open(tester);
        expect(find.byType(ErrorView), findsOneWidget, reason: name);
        setError(null);
        await tap(tester, 'Tekrar dene');
        expect(find.byType(TextField), findsOneWidget, reason: name);
      }
    });

    testWidgets('FR-TRD-11 pasif varlıkta form yoktur', (tester) async {
      backend.instruments.instruments = [instrument(1, 'THYAO', active: false)];
      await open(tester);
      expect(find.text('Emir verilemez'), findsOneWidget);
      expect(find.text('Bu varlık pasif.'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('FR-TRD-13 emir verilebilen portföy yoksa form yoktur', (
      tester,
    ) async {
      backend.portfolios.portfolios = [finishedLeague];
      await open(tester);
      expect(find.text('Emir verilemez'), findsOneWidget);
      expect(
        find.text('Emir verebileceğin bir portföyün yok.'),
        findsOneWidget,
      );
    });
  });

  group('Portföy', () {
    testWidgets('FR-TRD-14 seçicide sadece emir verilebilen portföyler var', (
      tester,
    ) async {
      backend.portfolios.portfolios = [
        personal,
        campusLeague,
        pendingLeague,
        finishedLeague,
        leftLeague,
      ];
      // Seçili portföyle emir verilemiyor: kişisel portföyle açılır.
      await open(tester, selectedPortfolio: pendingLeague.id);
      expect(picked('Kişisel portföy'), findsOneWidget);
      await tester.tap(find.byType(PortfolioPicker));
      await tester.pumpAndSettle();
      expect(find.byType(MenuItemButton), findsNWidgets(2));
      expect(
        find.widgetWithText(MenuItemButton, 'Kampüs Ligi'),
        findsOneWidget,
      );
    });

    testWidgets('FR-PRT-02 form seçili portföyle açılır, emir oradan gider', (
      tester,
    ) async {
      backend.portfolios.details[campusLeague.id] = portfolio(
        campusLeague.id,
        availableCash: 4200,
      );
      final container = await open(tester, selectedPortfolio: campusLeague.id);
      expect(picked('Kampüs Ligi'), findsOneWidget);
      expect(find.text('Kullanılabilir nakit: 4.200,00 ₺'), findsOneWidget);

      await pick(tester, 'Kişisel portföy');
      expect(find.text('Kullanılabilir nakit: 16.194,67 ₺'), findsOneWidget);
      expect(
        container.read(selectedPortfolioIdProvider),
        campusLeague.id,
        reason: 'emir gönderilene kadar seçili portföy değişmez',
      );
      await send(tester);
      expect(backend.orders.created.single.portfolioId, personal.id);
      expect(container.read(selectedPortfolioIdProvider), personal.id);
    });

    testWidgets('FR-TRD-13 form açıkken lig biterse yerine başka portföy '
        'geçmez', (tester) async {
      await open(tester, selectedPortfolio: campusLeague.id);
      await enter(tester, '25');
      backend.portfolios.portfolios = [
        personal,
        leaguePortfolio(campusLeague.id, status: 'FINISHED'),
      ];
      await tester.pump(const Duration(seconds: 60));
      await tester.pumpAndSettle();
      expect(picked('Portföy seç'), findsOneWidget);
      expect(picked('Kişisel portföy'), findsNothing);
      expect(quantity(tester), '25');

      await send(tester);
      expect(backend.orders.created, isEmpty);
      expect(find.text('Portföy seç'), findsNWidgets(2), reason: 'hata');

      await pick(tester, 'Kişisel portföy');
      expect(find.text('Portföy seç'), findsNothing);
      await send(tester);
      expect(backend.orders.created.single.portfolioId, personal.id);
    });

    testWidgets('FR-TRD-26 nakit ve adet okunamazsa karar backend\'indir', (
      tester,
    ) async {
      backend.portfolios.detailError = _offline;
      await open(tester);
      expect(find.text('Kullanılabilir nakit: okunamadı'), findsOneWidget);
      await tap(tester, 'Satım');
      expect(find.text('Satabileceğin: okunamadı'), findsOneWidget);
      expect(find.text('Tümünü sat'), findsNothing);
      await enter(tester, '500');
      await send(tester);
      expect(backend.orders.created.single.quantity, 500);
    });
  });

  group('Adet', () {
    testWidgets('FR-TRD-08 boş ve 0 gönderilmez, rakam dışı yazılamaz', (
      tester,
    ) async {
      await open(tester);
      for (final text in ['', '0', '000']) {
        await enter(tester, text);
        await send(tester);
        expect(find.text('Adet en az 1 olmalı'), findsOneWidget, reason: text);
      }
      expect(backend.orders.created, isEmpty);

      await enter(tester, '1,5 adet');
      expect(quantity(tester), '15');
      expect(find.text('Adet en az 1 olmalı'), findsNothing);
      await enter(tester, '12345678901');
      expect(quantity(tester), '123456789');
    });

    testWidgets('FR-TRD-08 "−" 1\'in altına inmez, "+" artırır', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.byTooltip('Bir azalt'));
      expect(quantity(tester), '1');
      await tester.tap(find.byTooltip('Bir artır'));
      await tester.tap(find.byTooltip('Bir artır'));
      await tester.pumpAndSettle();
      expect(quantity(tester), '3');
      expect(find.text('955,20 ₺'), findsOneWidget);
      await tester.tap(find.byTooltip('Bir azalt'));
      expect(quantity(tester), '2');
      await enter(tester, '');
      await tester.tap(find.byTooltip('Bir artır'));
      expect(quantity(tester), '1');
      await enter(tester, '999999999');
      await tester.tap(find.byTooltip('Bir artır'));
      expect(quantity(tester), '999999999');
    });

    testWidgets('FR-TRD-08 backend\'in adet hatası alanın altındadır', (
      tester,
    ) async {
      backend.orders.createError = const ApiException(
        status: 400,
        message: 'Adet en az 1 olmalı',
        fieldErrors: {'quantity': 'Adet çok büyük'},
      );
      await open(tester);
      await send(tester);
      expect(find.text('Adet çok büyük'), findsOneWidget);
      expect(find.byType(InfoBox), findsNothing);
    });

    testWidgets('FR-TRD-05 klavyenin bitti tuşu emri gönderir', (tester) async {
      await open(tester, side: OrderSide.sell);
      await enter(tester, '5');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      final request = backend.orders.created.single;
      expect((request.side, request.quantity), (OrderSide.sell, 5));
      expect(find.text('5 adet THYAO sattın.'), findsOneWidget);
    });

    testWidgets(
      'FR-MOB-10 fiyat değişince tutar değişir, adet ve imleç kalır',
      (tester) async {
        await open(tester);
        await enter(tester, '10');
        final controller = tester
            .widget<TextField>(find.byType(TextField))
            .controller!;
        controller.selection = const TextSelection.collapsed(offset: 1);
        backend.instruments.setPrice(1, 320);
        await tester.pump(const Duration(seconds: 5));
        await tester.pump();
        expect(find.text('Son fiyat 320,00 ₺'), findsOneWidget);
        expect(find.text('3.200,00 ₺'), findsOneWidget);
        expect(quantity(tester), '10');
        expect(controller.selection.baseOffset, 1);
      },
    );
  });

  group('Satım', () {
    testWidgets('FR-TRD-05 "Tümünü sat" satılabilecek adedi yazar', (
      tester,
    ) async {
      backend.portfolios.details[personal.id] = portfolio(
        personal.id,
        holdings: [holding(1, 'THYAO', quantity: 1200, reserved: 150)],
      );
      await open(tester, side: OrderSide.sell);
      expect(find.text('Satabileceğin: 1.050 adet'), findsOneWidget);
      await tap(tester, 'Tümünü sat');
      expect(quantity(tester), '1050');
      await send(tester);
      final request = backend.orders.created.single;
      expect((request.side, request.quantity), (OrderSide.sell, 1050));
    });

    testWidgets('INV-02 eldekinden fazla adet gönderilmez', (tester) async {
      await open(tester, side: OrderSide.sell);
      await enter(tester, '81');
      await send(tester);
      expect(find.text('En fazla 80 adet satabilirsin'), findsOneWidget);
      expect(backend.orders.created, isEmpty);

      // Aynı adet alımda serbesttir, hata da kalkar.
      await tap(tester, 'Alım');
      expect(find.text('En fazla 80 adet satabilirsin'), findsNothing);
      await tap(tester, 'Satım');
      await enter(tester, '80');
      await send(tester);
      expect(backend.orders.created.single.quantity, 80);
    });

    testWidgets('FR-TRD-07 pozisyon yokken satım gönderilmez', (tester) async {
      backend.portfolios.details[personal.id] = newPortfolio(personal.id);
      await open(tester, side: OrderSide.sell);
      expect(find.text('Satabileceğin: 0 adet'), findsOneWidget);
      expect(find.text('Tümünü sat'), findsNothing);
      await send(tester);
      expect(find.text('Bu portföyde satabileceğin THYAO yok'), findsOneWidget);
      expect(backend.orders.created, isEmpty);
    });
  });

  group('Kapalı piyasa', () {
    testWidgets('INV-06 kapalı piyasada uyarı görünür, buton kuyruğu söyler', (
      tester,
    ) async {
      backend.setBistOpen(false);
      backend.orders.answerStatus = OrderStatus.pending;
      await open(tester);
      expect(find.text('BIST kapalı'), findsOneWidget);
      expect(
        find.text(
          'Piyasa kapalı. Emrin bekleyen emir olarak kuyruğa alınır ve piyasa '
          'açılınca sırayla gerçekleşir. Şimdiki fiyattan değil, açılış '
          'fiyatından gerçekleşir. Bekleyen emir tutarı veya adedi bloke '
          'edilir.',
        ),
        findsOneWidget,
      );
      expect(find.text('Emri gönder'), findsNothing);
      await tap(tester, 'Emri kuyruğa gönder');
      expect(find.text('Emrin kuyruğa alındı'), findsOneWidget);
    });

    testWidgets('FR-TRD-10 piyasa form açıkken kapanırsa yazılan adet kalır', (
      tester,
    ) async {
      await open(tester);
      await enter(tester, '25');
      backend.setBistOpen(false);
      await tester.pump(const Duration(seconds: 60));
      await tester.pumpAndSettle();
      expect(find.text('BIST kapalı'), findsOneWidget);
      expect(find.text('Emri kuyruğa gönder'), findsOneWidget);
      expect(quantity(tester), '25');
    });
  });

  group('Gönderme', () {
    testWidgets('FR-TRD-02 iki dokunuş tek istek gönderir, form kilitlenir', (
      tester,
    ) async {
      final gate = backend.orders.gate = Completer<void>();
      await open(tester);
      final button = find.widgetWithText(FilledButton, 'Emri gönder');
      await tester.tap(button);
      await tester.tap(button);
      await tester.pump();
      expect(find.text('Emir gönderiliyor'), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
      await tester.tap(find.byTooltip('Bir artır'));
      await tester.tap(find.text('Satım'));
      await tester.tap(find.text('Emir gönderiliyor'));
      await tester.pump();
      expect(quantity(tester), '1');

      // Cevap geldi ama yeni sayfa daha çizilmedi: dokunuş ikinci emri vermez.
      gate.complete();
      await tester.idle();
      await tester.tap(find.byType(SubmitButton));
      await tester.pumpAndSettle();
      expect(backend.orders.created, hasLength(1));
      expect(backend.orders.created.single.side, OrderSide.buy);
      expect(find.byType(OrderResultScreen), findsOneWidget);
    });

    testWidgets('FR-TRD-01 nakdi aşan alımda da istek gider', (tester) async {
      await open(tester);
      await enter(tester, '5000');
      expect(find.text('1.592.000,00 ₺'), findsOneWidget);
      await send(tester);
      expect(backend.orders.created.single.quantity, 5000);
    });

    testWidgets('FR-TRD-01 reddedilen emirde neden ve Emirlerim bağlantısı', (
      tester,
    ) async {
      // Backend'in cümleleri. Mobil ayırt etmez, hepsini aynı yerde gösterir.
      for (final (requirement, reason) in [
        (
          'FR-TRD-01 ',
          'Yetersiz bakiye: kullanılabilir nakit bu alıma yetmiyor',
        ),
        ('FR-TRD-11 ', 'Bu varlık pasif, emir verilemez'),
        ('FR-MKT-07 ', 'Bu varlığın piyasası pasif, emir verilemez'),
        ('FR-TRD-13 ', 'Lig bitti, emir verilemez'),
        ('FR-TRD-14 ', 'Lig henüz başlamadı, emir verilemez'),
        ('FR-LGE-18 ', 'Bu ligden ayrıldınız, emir verilemez'),
        ('FR-TRD-15 ', 'Bu ligde bu piyasada işlem yapılamaz'),
        ('FR-TRD-29 ', 'İşlem tutarı en az 0,01 TL olmalı'),
      ]) {
        backend.orders
          ..created.clear()
          ..createError = ApiException(status: 422, message: reason);
        await open(tester);
        await enter(tester, '25');
        await send(tester);
        expect(
          find.widgetWithText(InfoBox, reason),
          findsOneWidget,
          reason: requirement,
        );
        expect(find.text(_ordersLink), findsOneWidget, reason: requirement);
        expect(quantity(tester), '25', reason: 'form dolu kalır');
        expect(backend.orders.created, hasLength(1));
      }

      // Form değişince eski neden kalkar.
      await tester.tap(find.byTooltip('Bir artır'));
      await tester.pumpAndSettle();
      expect(find.byType(InfoBox), findsNothing);
      expect(find.text(_ordersLink), findsNothing);
    });

    testWidgets('FR-TRD-01 reddedilen emir bağlantıdan nedeniyle görülür', (
      tester,
    ) async {
      const reason = 'Yetersiz bakiye: kullanılabilir nakit bu alıma yetmiyor';
      backend.orders
        ..createError = const ApiException(status: 422, message: reason)
        ..orders = [
          order(
            9,
            portfolioId: campusLeague.id,
            status: OrderStatus.rejected,
            rejectReason: reason,
          ),
        ];
      await open(tester);
      await pick(tester, 'Kampüs Ligi');
      await send(tester);
      await tap(tester, _ordersLink);
      expect(find.byType(OrdersScreen), findsOneWidget);
      expect(find.text('Reddedildi'), findsOneWidget);
      expect(find.text(reason), findsOneWidget);

      await tester.tap(find.byTooltip('Geri'));
      await tester.pumpAndSettle();
      expect(find.byType(OrderScreen), findsOneWidget);
      expect(picked('Kampüs Ligi'), findsOneWidget);
    });

    testWidgets('FR-TRD-02 cevap gelmeyen emir yinelenmez', (tester) async {
      backend.orders.createError = _offline;
      await open(tester);
      await enter(tester, '25');
      await send(tester);
      await tester.pump(const Duration(minutes: 1));
      expect(backend.orders.created, hasLength(1));
      expect(find.text(_uncertain), findsOneWidget);
      expect(find.text(_ordersLink), findsOneWidget);
      expect(quantity(tester), '25');
      expect(find.text('Emri gönder'), findsOneWidget, reason: 'kilit açılır');
    });

    testWidgets('FR-TRD-12 404\'te mesaj görünür, portföy listesi yenilenir', (
      tester,
    ) async {
      for (final (status, message) in [
        (404, 'Portföy bulunamadı'),
        (409, 'Kayıt çakışması'),
        (500, 'Genel bir hata oluştu'),
      ]) {
        backend.orders.createError = ApiException(
          status: status,
          message: message,
        );
        await open(tester);
        final before = backend.portfolios.listRequests;
        await send(tester);
        expect(find.widgetWithText(InfoBox, message), findsOneWidget);
        expect(find.text(_ordersLink), findsNothing, reason: 'emir oluşmadı');
        expect(backend.portfolios.listRequests, before + 1);
      }
    });
  });

  group('Yetki', () {
    testWidgets('FR-TRD-17 İzleyici emir formunu açamaz', (tester) async {
      await open(tester, auth: FakeAuthRepository(user: viewer));
      expect(find.byType(OrderScreen), findsNothing);
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(backend.portfolios.listRequests, 0);
    });

    testWidgets('FR-TRD-17 form açıkken yetki kalkarsa Ana sayfa', (
      tester,
    ) async {
      final auth = FakeAuthRepository();
      final container = await open(tester, auth: auth);
      expect(find.byType(OrderScreen), findsOneWidget);
      auth.user = viewer;
      await refreshPermissions(tester, container);
      expect(find.byType(OrderScreen), findsNothing);
      expect(find.byType(DashboardScreen), findsOneWidget);
    });

    testWidgets('INV-08 geliştirici modunda istek gider, backend\'in 403\'ü '
        'görünür', (tester) async {
      // Gerçek istemci: mesajı oturum katmanının gösterdiği de denenir.
      final adapter = FakeHttpAdapter(
        (_) => errorAnswer(403, '1006', 'Bu işlem için yetkiniz yok'),
      );
      await open(
        tester,
        auth: FakeAuthRepository(user: viewer),
        developerMode: true,
        overrides: [
          apiClientProvider.overrideWith(
            (ref) => ApiClient(
              baseUrl: 'https://example.com/api/v1',
              tokenStorage: ref.watch(tokenStorageProvider),
              httpAdapter: adapter,
            ),
          ),
          ...backend.overridesWith(
            orders: orderRepositoryProvider.overrideWith(
              (ref) => OrderRepositoryImpl(ref.watch(apiClientProvider)),
            ),
          ),
        ],
      );
      expect(find.text('Portföy okunamıyor'), findsOneWidget);
      expect(find.byType(PortfolioPicker), findsNothing);
      await tester.tap(find.text('Emri gönder'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(adapter.requests.single.path, '/orders');
      expect(adapter.requests.single.data, containsPair('portfolioId', 0));
      expect(find.text('Bu işlem için yetkiniz yok'), findsOneWidget);
      expect(
        find.widgetWithText(SnackBar, 'Bu işlem için yetkiniz yok'),
        findsOneWidget,
      );
      expect(find.byType(OrderResultScreen), findsNothing);
      expect(find.byType(OrderScreen), findsOneWidget);
      expect(backend.portfolios.listRequests, 0);
      expect(backend.portfolios.detailRequests, isEmpty);
    });
  });
}
