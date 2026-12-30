// P06 – Portföy ekranı testleri
import 'dart:async';

import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/core/theme/app_theme.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/providers/portfolio_providers.dart';
import 'package:borsalig_mobile/screens/markets/instrument_detail_screen.dart';
import 'package:borsalig_mobile/screens/markets/markets_screen.dart';
import 'package:borsalig_mobile/screens/portfolio/holding_row.dart';
import 'package:borsalig_mobile/screens/portfolio/portfolio_screen.dart';
import 'package:borsalig_mobile/screens/trading/order_screen.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/portfolio_picker.dart';
import 'package:borsalig_mobile/widgets/refresh_bar.dart';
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
  });

  /// Bütün uygulama, Portföy sekmesi açık.
  Future<ProviderContainer> open(
    WidgetTester tester, {
    User user = investor,
    int? selected,
    bool settle = true,
  }) async {
    final container = await pumpSession(
      tester,
      FakeAuthRepository(user: user),
      savedToken: 'token-1',
      overrides: backend.overrides,
    );
    if (selected != null) {
      container.read(selectedPortfolioIdProvider.notifier).select(selected);
    }
    container.read(routerProvider).go(Routes.portfolio);
    settle ? await tester.pumpAndSettle() : await tester.pump();
    return container;
  }

  /// Özet satırının değeri.
  String valueOf(WidgetTester tester, String label) {
    final row = find.ancestor(of: find.text(label), matching: find.byType(Row));
    final texts = tester.widgetList<Text>(
      find.descendant(of: row.first, matching: find.byType(Text)),
    );
    return texts.last.data!;
  }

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

  group('Özet', () {
    testWidgets('FR-PRT-03 bütün değerler cevaptaki gibi yazılır', (
      tester,
    ) async {
      await open(tester);
      expect(find.text('100.976,02 ₺'), findsOneWidget);
      expect(find.text('Kâr +976,02 ₺'), findsOneWidget);
      expect(valueOf(tester, 'Hisse değeri'), '82.933,50 ₺');
      expect(valueOf(tester, 'Nakit'), '18.042,52 ₺');
      expect(valueOf(tester, 'Bloke'), '1.847,85 ₺');
      expect(valueOf(tester, 'Kullanılabilir nakit'), '16.194,67 ₺');
      expect(valueOf(tester, 'Başlangıç bakiyesi'), '100.000,00 ₺');
    });

    testWidgets('INV-03 birbirini tutmayan değerler de olduğu gibi yazılır', (
      tester,
    ) async {
      backend.portfolios.details[personal.id] = portfolio(
        personal.id,
        cashBalance: 10,
        reservedCash: 3,
        availableCash: 1,
        holdingsValue: 5,
        totalValue: 99,
        profitLoss: 42,
      );
      await open(tester);
      expect(find.text('99,00 ₺'), findsOneWidget);
      expect(find.text('Kâr +42,00 ₺'), findsOneWidget);
      expect(valueOf(tester, 'Kullanılabilir nakit'), '1,00 ₺');
    });

    testWidgets('INV-01 eksi nakit gizlenmez', (tester) async {
      backend.portfolios.details[personal.id] = portfolio(
        personal.id,
        cashBalance: -5.5,
        availableCash: -5.5,
      );
      await open(tester);
      expect(valueOf(tester, 'Nakit'), '−5,50 ₺');
      expect(valueOf(tester, 'Kullanılabilir nakit'), '−5,50 ₺');
    });

    testWidgets('FR-TRD-25 bloke 0 olsa da yazılır', (tester) async {
      backend.portfolios.details[personal.id] = portfolio(
        personal.id,
        reservedCash: 0,
      );
      await open(tester);
      expect(valueOf(tester, 'Bloke'), '0,00 ₺');
    });

    testWidgets('FR-PRT-04 bantta kâr, zarar ve sıfır kelimeyle yazılır', (
      tester,
    ) async {
      final colors = AppTheme.light.extension<AppColors>()!;
      for (final (amount, text, color) in [
        (976.02, 'Kâr +976,02 ₺', colors.accent),
        (-514.52, 'Zarar −514,52 ₺', colors.onBand),
        (0.0, 'Kâr/zarar 0,00 ₺', colors.onBand),
      ]) {
        backend.portfolios.details[personal.id] = portfolio(
          personal.id,
          profitLoss: amount,
        );
        await open(tester);
        expect(tester.widget<Text>(find.text(text)).style!.color, color);
      }
    });

    testWidgets('FR-PRT-07 "İşlem geçmişi" İşlemler sekmesini açar', (
      tester,
    ) async {
      backend.portfolios.trades = [trade(1)];
      await open(tester);
      await tester.tap(find.text('İşlem geçmişi'));
      await tester.pumpAndSettle();
      expect(find.text('ETH  Alım, 5 adet'), findsOneWidget);
    });
  });

  group('Pozisyonlar', () {
    testWidgets('FR-TRD-04 satırda adet, ortalama maliyet ve kâr/zarar', (
      tester,
    ) async {
      backend.portfolios.details[personal.id] = portfolio(
        personal.id,
        holdings: [
          holding(
            2,
            'AKBNK',
            quantity: 120,
            reserved: 10,
            avgCost: 151.2,
            currentPrice: 158.2,
            marketValue: 18984,
            profitLoss: 840,
            profitLossPercent: 4.63,
          ),
          holding(
            3,
            'GARAN',
            quantity: 1500,
            profitLoss: -514.52,
            profitLossPercent: -1.2,
          ),
        ],
      );
      await open(tester);
      expect(find.text('AKBNK  120 adet, 10 bloke'), findsOneWidget);
      expect(find.text('Maliyet 151,20, şimdi 158,20'), findsOneWidget);
      expect(find.text('18.984,00 ₺'), findsOneWidget);
      expect(find.text('+840,00 ₺ (+%4,63)'), findsOneWidget);
      expect(find.text('GARAN  1.500 adet'), findsOneWidget);
      expect(find.text('−514,52 ₺ (−%1,20)'), findsOneWidget);
    });

    testWidgets('FR-TRD-06 tamamı satılan pozisyon yenilenince kalkar', (
      tester,
    ) async {
      await open(tester);
      expect(find.byType(HoldingRow), findsOneWidget);
      backend.portfolios.details[personal.id] = newPortfolio(personal.id);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.byType(HoldingRow), findsNothing);
      expect(find.text('Henüz pozisyonun yok'), findsOneWidget);
    });

    testWidgets('FR-PRT-01 yeni kullanıcı 100.000 ₺ ve boş portföy görür', (
      tester,
    ) async {
      backend.portfolios.details[personal.id] = newPortfolio(personal.id);
      await open(tester);
      expect(picked('Kişisel portföy'), findsOneWidget);
      expect(find.text('100.000,00 ₺'), findsWidgets);
      expect(find.text('Kâr/zarar 0,00 ₺'), findsOneWidget);
      expect(find.text("Piyasalar'dan alım yapabilirsin."), findsOneWidget);
      await tester.ensureVisible(find.text('Piyasalara git'));
      await tester.tap(find.text('Piyasalara git'));
      await tester.pumpAndSettle();
      expect(find.byType(MarketsScreen), findsOneWidget);
    });

    testWidgets('FR-PRT-03 satıra dokununca varlık detayı açılır', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.text('THYAO  80 adet'));
      await tester.pumpAndSettle();
      expect(find.byType(InstrumentDetailScreen), findsOneWidget);
      expect(find.text('318,40 ₺'), findsOneWidget);
    });

    testWidgets('FR-PRT-02 "⋮" menüsü emri bu portföyle açar', (tester) async {
      await open(tester, selected: campusLeague.id);
      for (final (label, available) in [
        ('Al', 'Kullanılabilir nakit: 16.194,67 ₺'),
        ('Sat', 'Satabileceğin: 80 adet'),
      ]) {
        await tester.tap(find.byTooltip('THYAO seçenekleri'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(find.byType(OrderScreen), findsOneWidget);
        expect(picked('Kampüs Ligi'), findsOneWidget);
        expect(find.text(available), findsOneWidget);
        await tester.tap(find.byTooltip('Geri'));
        await tester.pumpAndSettle();
      }
    });

    testWidgets('FR-TRD-17 emir yetkisi yoksa "⋮" yoktur', (tester) async {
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
      expect(find.byType(HoldingRow), findsOneWidget);
      expect(find.byTooltip('THYAO seçenekleri'), findsNothing);
    });
  });

  group('Lig portföyleri', () {
    testWidgets('FR-LGE-16 emir verilemeyen portföyde açıklama var, "⋮" yok', (
      tester,
    ) async {
      backend.portfolios.portfolios = [
        personal,
        campusLeague,
        pendingLeague,
        finishedLeague,
        leftLeague,
      ];
      for (final (requirement, id, notice) in [
        (
          'FR-LGE-16 ',
          finishedLeague.id,
          'Bu lig bitti. Portföy değeri güncel fiyatla değişir, lig sonucun '
              'sıralamada sabittir.',
        ),
        (
          'FR-LGE-23 ',
          pendingLeague.id,
          'Bu portföyle emir verilemez. Lig henüz başlamadı.',
        ),
        (
          'FR-LGE-18 ',
          leftLeague.id,
          'Bu portföyle emir verilemez. Bu ligden ayrıldın.',
        ),
      ]) {
        await open(tester, selected: id);
        expect(
          find.widgetWithText(InfoBox, notice),
          findsOneWidget,
          reason: requirement,
        );
        expect(find.byType(HoldingRow), findsOneWidget, reason: requirement);
        expect(
          find.byTooltip('THYAO seçenekleri'),
          findsNothing,
          reason: requirement,
        );
      }

      // Boş portföyde de alıma yönlendirilmez.
      backend.portfolios.details[pendingLeague.id] = newPortfolio(
        pendingLeague.id,
      );
      await open(tester, selected: pendingLeague.id);
      expect(find.text('Henüz pozisyonun yok'), findsOneWidget);
      expect(find.text('Piyasalara git'), findsNothing);

      await open(tester, selected: campusLeague.id);
      expect(find.byType(InfoBox), findsNothing);
      expect(find.byTooltip('THYAO seçenekleri'), findsOneWidget);
    });

    testWidgets('FR-PRT-02 seçim Emirlerim\'le ortaktır', (tester) async {
      await open(tester);
      await pick(tester, 'Kampüs Ligi');
      expect(backend.portfolios.detailRequests.last, campusLeague.id);
      await tester.tap(find.text('İşlem geçmişi'));
      await tester.pumpAndSettle();
      expect(picked('Kampüs Ligi'), findsOneWidget);
      await pick(tester, 'Kişisel portföy');
      await tester.tap(find.byTooltip('Geri'));
      await tester.pumpAndSettle();
      expect(picked('Kişisel portföy'), findsOneWidget);
    });

    testWidgets('FR-LGE-21 seçili portföy silinirse kişisel portföy açılır', (
      tester,
    ) async {
      await open(tester, selected: campusLeague.id);
      expect(picked('Kampüs Ligi'), findsOneWidget);
      backend.portfolios
        ..remove(campusLeague.id)
        ..details[personal.id] = portfolio(personal.id, totalValue: 55555);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(picked('Kişisel portföy'), findsOneWidget);
      expect(find.text('55.555,00 ₺'), findsOneWidget);
      expect(
        find.widgetWithText(SnackBar, 'Portföy bulunamadı'),
        findsOneWidget,
      );
    });

    testWidgets('FR-LGE-09 çıkarılan kullanıcı portföyü yeniden açamaz', (
      tester,
    ) async {
      await open(tester, selected: campusLeague.id);
      backend.portfolios.remove(campusLeague.id);
      await tester.pump(const Duration(seconds: 60));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(PortfolioPicker));
      await tester.pumpAndSettle();
      expect(find.byType(MenuItemButton), findsOneWidget);
      expect(find.text('Kampüs Ligi'), findsNothing);
    });
  });

  group('Yükleme ve yenileme', () {
    testWidgets('NFR-MOB-02 ilk yüklemede gösterge, hatada Tekrar dene', (
      tester,
    ) async {
      backend.portfolios.gate = Completer();
      await open(tester, settle: false);
      expect(find.byType(LoadingView), findsOneWidget);
      backend.portfolios
        ..gate!.complete()
        ..gate = null
        ..error = _offline;

      await open(tester);
      expect(find.byType(ErrorView), findsOneWidget);
      backend.portfolios
        ..error = null
        ..detailError = _offline;
      await tester.tap(find.text('Tekrar dene'));
      await tester.pumpAndSettle();
      expect(
        find.byType(ErrorView),
        findsOneWidget,
        reason: 'portföyün hatası',
      );
      expect(
        picked('Kişisel portföy'),
        findsOneWidget,
        reason: 'başka portföye geçilebilir',
      );
      backend.portfolios.detailError = null;
      await tester.tap(find.text('Tekrar dene'));
      await tester.pumpAndSettle();
      expect(find.text('100.976,02 ₺'), findsOneWidget);
    });

    testWidgets('FR-MOB-10 aralıkla yenilenir, hatada son değerler kalır', (
      tester,
    ) async {
      await open(tester);
      backend.portfolios.details[personal.id] = portfolio(
        personal.id,
        totalValue: 101500,
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();
      expect(find.text('101.500,00 ₺'), findsOneWidget);

      backend.portfolios.detailError = _offline;
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();
      expect(find.text('101.500,00 ₺'), findsOneWidget);
      expect(find.byType(StaleBar), findsOneWidget);
    });

    testWidgets('FR-MOB-10 başka sekmedeyken portföy okunmaz', (tester) async {
      await open(tester);
      await tester.tap(find.text('Menü'));
      await tester.pumpAndSettle();
      expect(find.byType(PortfolioScreen), findsNothing);
      final before = (
        backend.portfolios.listRequests,
        backend.portfolios.detailRequests.length,
      );
      await tester.pump(const Duration(minutes: 3));
      expect((
        backend.portfolios.listRequests,
        backend.portfolios.detailRequests.length,
      ), before);
    });

    testWidgets('FR-PRT-05 aşağı çekince şerit açılır, portföy yenilenir', (
      tester,
    ) async {
      await open(tester);
      final before = backend.portfolios.detailRequests.length;
      final gate = backend.portfolios.gate = Completer<void>();
      await tester.fling(find.text('Hisse değeri'), const Offset(0, 400), 1000);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(
        find.widgetWithText(RefreshBar, 'Portföy yenileniyor'),
        findsOneWidget,
      );
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(RefreshBar), findsNothing);
      expect(backend.portfolios.detailRequests.length, greaterThan(before));
    });
  });
}
