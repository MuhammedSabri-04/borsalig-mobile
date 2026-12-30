// P04 – Ekranların ölçü ve kontrast testleri, P05 – Piyasalar ve varlık detayı,
// P06 – emir ve portföy ekranları
import 'dart:async';
import 'dart:math';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/core/theme/app_theme.dart';
import 'package:borsalig_mobile/models/instrument.dart';
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/models/price_point.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/screens/markets/market_filter.dart';
import 'package:borsalig_mobile/screens/trading/order_result_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_backend.dart';
import '../support/fake_settings_storage.dart';
import '../support/pump_app.dart';
import '../support/pump_session.dart';
import '../support/test_market_data.dart';
import '../support/test_portfolio_data.dart';
import '../support/test_users.dart';

/// Ekranı açmak için uygulama açıldıktan sonra yapılacaklar.
typedef _Steps = Future<void> Function(WidgetTester tester);

class _Case {
  const _Case({
    required this.repository,
    required this.signedIn,
    required this.steps,
    required this.text,
    this.overrides = _marketOverrides,
  });

  final FakeAuthRepository Function() repository;
  final bool signedIn;
  final _Steps? steps;

  /// Ekranın açıldığını gösteren metin.
  final String text;
  final List<Override> Function() overrides;
}

/// Piyasa ekranlarının verisi. [error] varlıkları, [marketError] süzgeci,
/// [pricesError] sadece grafiği bozar.
List<Override> _marketOverrides({
  List<Instrument>? instruments,
  List<PricePoint>? prices,
  ApiException? error,
  ApiException? marketError,
  ApiException? pricesError,
}) {
  final backend = FakeBackend();
  backend.instruments
    ..instruments = instruments ?? backend.instruments.instruments
    ..prices = prices ?? backend.instruments.prices
    ..error = error
    ..pricesError = pricesError;
  backend.markets.error = marketError;
  return backend.overrides;
}

/// Adın ve fiyatın en uzun hâlleri: 100 karakter ad, 6 harf sembol.
final _longInstruments = [
  for (final item in instruments)
    instrument(
      item.id,
      item.symbol,
      name: 'Uzun adlı varlık ' * 6,
      marketCode: item.marketCode,
      price: 95000.1234,
      active: false,
    ),
];

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Menü, dar ekranda altta etiketiyle, geniş ekranda yanda simgesiyledir.
Future<void> _openMenu(WidgetTester tester) =>
    _tap(tester, find.byIcon(Icons.menu));

Future<void> _openMarkets(WidgetTester tester) =>
    _tap(tester, find.byIcon(Icons.show_chart));

Future<void> _openPortfolio(WidgetTester tester) =>
    _tap(tester, find.byIcon(Icons.work_outline));

Future<void> _openDetail(WidgetTester tester) async {
  await _openMarkets(tester);
  await _tap(tester, find.text('AAPL'));
}

/// Uygulamanın üstüne [route] sayfasını açar.
_Steps _open(String route, {Object? extra}) => (tester) async {
  unawaited(
    GoRouter.of(tester.element(find.byType(Scaffold).last))
        .push(route, extra: extra),
  );
  await tester.pumpAndSettle();
};

/// 100 karakterlik lig adı ve sekiz haneli tutarlar.
final _longLeague = leaguePortfolio(20, name: '${'Uzun adlı lig ' * 7}ve');

List<Override> _longTradingOverrides({OrderStatus? status}) {
  final backend = FakeBackend()..setBistOpen(false);
  const large = 99999999.99;
  const reason =
      'Yetersiz bakiye: kullanılabilir nakit bu alıma yetmiyor, '
      'bekleyen emirler de nakdi bloke eder';
  backend.portfolios
    ..portfolios = [_longLeague, personal]
    ..trades = [
      trade(
        1,
        symbol: 'KRDMD',
        quantity: 999999,
        price: large,
        commission: large,
      ),
    ]
    ..details[_longLeague.id] = portfolio(
      _longLeague.id,
      cashBalance: -large,
      reservedCash: large,
      availableCash: large,
      holdingsValue: large,
      totalValue: large,
      profitLoss: -large,
      holdings: [
        holding(
          1,
          'KRDMD',
          quantity: 999999,
          reserved: 99999,
          avgCost: 95000.1234,
          currentPrice: 95000.1234,
          marketValue: large,
          profitLoss: large,
          profitLossPercent: 1234.56,
        ),
      ],
    );
  backend.orders
    ..createError = const ApiException(status: 422, message: reason)
    ..orders = [
      for (final (id, status) in OrderStatus.values.indexed)
        order(
          id,
          portfolioId: _longLeague.id,
          symbol: 'KRDMD',
          status: status,
          quantity: 999999,
          price: 95000.1234,
          commission: large,
          reservedAmount: large,
          rejectReason: reason,
        ),
    ];
  return backend.overrides;
}

const _longWait = 'Açılış, uzun bekleme';
const _longMarkets = 'Piyasalar, uzun metin';
const _longOrder = 'Emir ver, uzun metin ve hata';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');

const _error = ApiException(
  message: 'Sunucuya ulaşılamadı, internet bağlantını kontrol et',
);

final _cases = <String, _Case>{
  'Açılış': _Case(
    repository: () => FakeAuthRepository()..gate = Completer(),
    signedIn: true,
    steps: null,
    text: 'Sunucuya bağlanılıyor',
  ),
  _longWait: _Case(
    repository: () => FakeAuthRepository()..gate = Completer(),
    signedIn: true,
    steps: (tester) => tester.pump(const Duration(seconds: 11)),
    text: 'Sunucu uyanıyor, bu 1–2 dakika sürebilir.',
  ),
  'Açılış hatası': _Case(
    repository: () => FakeAuthRepository()..error = _error,
    signedIn: true,
    steps: null,
    text: 'Tekrar dene',
  ),
  'Giriş': _Case(
    repository: FakeAuthRepository.new,
    signedIn: false,
    steps: null,
    text: 'Hesabın yok mu?',
  ),
  'Giriş hatası': _Case(
    repository: () => FakeAuthRepository()..error = _error,
    signedIn: false,
    steps: (tester) async {
      await tester.enterText(find.byType(TextFormField).first, 'e@example.com');
      await tester.enterText(find.byType(TextFormField).last, 'ornek-sifre');
      await _tap(tester, find.widgetWithText(FilledButton, 'Giriş yap'));
    },
    text: _error.message,
  ),
  'Kayıt': _Case(
    repository: FakeAuthRepository.new,
    signedIn: false,
    steps: (tester) => _tap(tester, find.text('Kayıt ol')),
    text: 'Zaten hesabın var mı?',
  ),
  'Kayıt hatası': _Case(
    repository: FakeAuthRepository.new,
    signedIn: false,
    steps: (tester) async {
      await _tap(tester, find.text('Kayıt ol'));
      await _tap(tester, find.widgetWithText(FilledButton, 'Kayıt ol'));
    },
    text: 'Görünen ad boş olamaz',
  ),
  'Ana sayfa': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: null,
    text: 'Merhaba, Elif Demir',
  ),
  'Çıkış diyaloğu': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: (tester) => _tap(tester, find.text('Çıkış yap')),
    text: 'Çıkış yapılsın mı?',
  ),
  'Menü': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _openMenu,
    text: 'Emirlerim',
  ),
  'Piyasalar': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _openMarkets,
    text: 'Tüm sektörler',
  ),
  _longMarkets: _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: (tester) async {
      await _openMarkets(tester);
      await _tap(tester, find.widgetWithText(InkWell, 'CRYPTO').first);
    },
    text: 'Kripto para piyasası: Gün boyu açık',
    overrides: () => _marketOverrides(instruments: _longInstruments),
  ),
  'Piyasalar, boş': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _openMarkets,
    text: 'Aramana uyan varlık yok',
    overrides: () => _marketOverrides(instruments: const []),
  ),
  'Piyasalar, hata': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _openMarkets,
    text: 'Süzgeç okunamadı',
    overrides: () => _marketOverrides(error: _offline, marketError: _offline),
  ),
  'Varlık detayı': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _openDetail,
    text: 'NASDAQ kapalı',
  ),
  'Varlık detayı, uzun metin ve grafik hatası': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _openDetail,
    text: 'Pasif',
    overrides: () =>
        _marketOverrides(instruments: _longInstruments, pricesError: _offline),
  ),
  'Varlık detayı, geçmiş yok': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _openDetail,
    text: 'Henüz fiyat geçmişi yok',
    overrides: () => _marketOverrides(prices: const []),
  ),
  'Emir ver': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _open(Routes.order(1, OrderSide.sell)),
    text: 'Tümünü sat',
  ),
  _longOrder: _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.order(1, OrderSide.buy))(tester);
      await _tap(tester, find.text('Kişisel portföy'));
      await _tap(tester, find.widgetWithText(MenuItemButton, _longLeague.name));
      await tester.enterText(find.byType(TextField), '999999999');
      await _tap(tester, find.text('Emri kuyruğa gönder'));
    },
    text: "Emirlerim'de gör",
    overrides: _longTradingOverrides,
  ),
  'Emir sonucu': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _open(
      Routes.orderResult,
      extra: OrderOutcome(
        order: order(1, status: OrderStatus.pending),
        portfolioName: _longLeague.name,
      ),
    ),
    text: 'Emrin kuyruğa alındı',
  ),
  'Emirlerim': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _open(Routes.orders),
    text: 'Bu portföyde henüz emir yok',
  ),
  'Emirlerim, uzun metin': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: (tester) async {
      await _open(Routes.orders)(tester);
      await _tap(tester, find.text('Kişisel portföy'));
      await _tap(tester, find.widgetWithText(MenuItemButton, _longLeague.name));
    },
    text: 'Bloke 99.999.999,99 ₺',
    overrides: _longTradingOverrides,
  ),
  'İşlemler, uzun metin': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _open(Routes.trades),
    text: 'Komisyon 99.999.999,99 ₺',
    overrides: _longTradingOverrides,
  ),
  'Portföy': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _openPortfolio,
    text: 'İşlem geçmişi',
  ),
  'Portföy, uzun metin': _Case(
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: (tester) async {
      await _openPortfolio(tester);
      await _tap(tester, find.text('Kişisel portföy'));
      await _tap(tester, find.widgetWithText(MenuItemButton, _longLeague.name));
    },
    text: 'Zarar −99.999.999,99 ₺',
    overrides: _longTradingOverrides,
  ),
};

double _contrast(Color a, Color b) {
  final lighter = max(a.computeLuminance(), b.computeLuminance());
  final darker = min(a.computeLuminance(), b.computeLuminance());
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  // Ekran dışında kalan öğeye dokunan adım testi düşürür, uyarıyla geçmez.
  setUpAll(() => WidgetController.hitTestWarningShouldBeFatal = true);
  tearDownAll(() => WidgetController.hitTestWarningShouldBeFatal = false);

  test('NFR-MOB-11 petrol zemindeki ikincil yazı iki temada okunur', () {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      final colors = theme.extension<AppColors>()!;
      expect(
        _contrast(colors.onBandSoft, colors.band),
        greaterThanOrEqualTo(4.5),
      );
    }
  });

  Future<void> open(
    WidgetTester tester,
    _Case screen, {
    Size size = normalPhone,
    double textScale = 1,
    bool dark = false,
  }) async {
    await pumpSession(
      tester,
      screen.repository(),
      savedToken: screen.signedIn ? 'token-1' : null,
      size: size,
      textScale: textScale,
      settings: FakeSettingsStorage(themeMode: dark ? 'dark' : 'light'),
      overrides: screen.overrides(),
    );
    await screen.steps?.call(tester);
    await tester.pumpAndSettle();
    expect(find.text(screen.text), findsOneWidget);
  }

  testWidgets('NFR-MOB-11 piyasa süzgecinin yazıları iki temada okunur', (
    tester,
  ) async {
    for (final dark in [false, true]) {
      await open(tester, _cases[_longMarkets]!, dark: dark);
      final filter = find.byType(MarketFilter);
      final surface = Theme.of(tester.element(filter)).colorScheme.surface;
      final texts = tester.renderObjectList<RenderParagraph>(
        find.descendant(of: filter, matching: find.byType(RichText)),
      );
      expect(texts, isNotEmpty);
      for (final text in texts) {
        expect(
          _contrast(text.text.style!.color!, surface),
          greaterThanOrEqualTo(4.5),
          reason: '${text.text.toPlainText()}, koyu: $dark',
        );
      }
    }
  });

  testWidgets('NFR-MOB-01 klavye açıkken formların butonuna ulaşılır', (
    tester,
  ) async {
    for (final (name, button) in [
      ('Giriş hatası', 'Giriş yap'),
      ('Kayıt hatası', 'Kayıt ol'),
      (_longOrder, 'Emri kuyruğa gönder'),
    ]) {
      await open(tester, _cases[name]!, size: smallPhone, textScale: 1.3);
      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      await tester.pumpAndSettle();
      final submit = find.widgetWithText(FilledButton, button);
      await tester.ensureVisible(submit);
      await tester.pumpAndSettle();
      expect(submit.hitTestable(), findsOneWidget, reason: name);
      expect(tester.getRect(submit).bottom, lessThanOrEqualTo(640 - 280));
      expect(tester.takeException(), isNull, reason: name);
      tester.view.resetViewInsets();
    }
  });

  testWidgets('NFR-MOB-01 klavye açıkken adet alanı görünür ve yazılan kalır', (
    tester,
  ) async {
    // Yatayda klavye daha alçaktır.
    for (final (size, scale, keyboard) in [
      (smallPhone, 1.3, 280.0),
      (normalPhone, 1.0, 280.0),
      (landscapePhone, 1.0, 200.0),
    ]) {
      await open(tester, _cases['Emir ver']!, size: size, textScale: scale);
      final field = find.byType(TextField);
      await tester.ensureVisible(field);
      await tester.enterText(field, '45');
      // Klavye yer kaplayınca alt çubuk içerikle kaymaya başlar.
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await tester.pumpAndSettle();
      expect(field.hitTestable(), findsOneWidget, reason: '$size');
      expect(find.text('45'), findsOneWidget, reason: '$size');
      expect(
        tester.testTextInput.isVisible,
        isTrue,
        reason: 'odak kaybolmaz, $size',
      );
      expect(tester.takeException(), isNull, reason: '$size');
      tester.view.resetViewInsets();
    }
  });

  testWidgets('NFR-MOB-01 klavye açıkken arama kutusu görünür ve taşmaz', (
    tester,
  ) async {
    for (final size in [smallPhone, landscapePhone]) {
      await open(tester, _cases['Piyasalar']!, size: size);
      await tester.showKeyboard(find.byType(TextField));
      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      await tester.pumpAndSettle();
      expect(find.byType(TextField).hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull, reason: '$size');
      tester.view.resetViewInsets();
    }
  });

  testWidgets('NFR-MOB-01 en uzun ad taşmaz', (tester) async {
    final name = 'Abdurrahman Müşerref ' * 2 + 'Yıldırım';
    expect(name.length, 50);
    final user = User(
      id: investor.id,
      email: investor.email,
      displayName: name,
      roleCode: investor.roleCode,
      permissions: investor.permissions,
    );
    await pumpSession(
      tester,
      FakeAuthRepository(user: user),
      savedToken: 'token-1',
      size: smallPhone,
      textScale: 1.3,
    );
    expect(find.text('Merhaba, $name'), findsOneWidget);
    await _openMenu(tester);
    expect(find.text('$name · Yatırımcı'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final MapEntry(key: name, value: screen) in _cases.entries) {
    testWidgets('NFR-MOB-01 $name küçük, büyük yazılı ve yatay ekrana sığar', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      for (final (size, scale) in [
        (smallPhone, 1.0),
        (smallPhone, 1.3),
        (normalPhone, 1.0),
        (landscapePhone, 1.0),
      ]) {
        await open(tester, screen, size: size, textScale: scale);
        expect(tester.takeException(), isNull, reason: '$size x$scale');
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      }
      semantics.dispose();
    });

    // Hazır denetim ince yazıda harfin yumuşatılmış kenarını yazı rengi
    // sanabiliyor. Bu iki ekranın yazı rengi doğrudan hesaplanır.
    if (name == _longWait || name == _longMarkets) continue;

    for (final dark in [false, true]) {
      final theme = dark ? 'koyu' : 'açık';
      testWidgets('NFR-MOB-11 $name $theme temada okunur ve dokunulur', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await open(tester, screen, dark: dark);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        semantics.dispose();
      });
    }
  }
}
