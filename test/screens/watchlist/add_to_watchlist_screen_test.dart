// P08 – Takip listesine ekle ekranı testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/screens/watchlist/add_to_watchlist_screen.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/fake_watchlist_repository.dart';
import '../../support/pump_session.dart';
import '../../support/test_market_data.dart';

void main() {
  late FakeBackend backend;
  late FakeWatchlistRepository repository;

  setUp(() {
    backend = FakeBackend();
    // THYAO'nun id'si 1'dir ve "Uzun vade"de zaten vardır.
    repository = backend.watchlists
      ..lists = [
        watchlist(5, 'Uzun vade', ['THYAO']),
        watchlist(6, 'Favoriler', ['BTC']),
        watchlist(7, 'Kripto'),
      ];
  });

  Future<void> open(WidgetTester tester, {bool settle = true}) async {
    final container = await pumpSession(
      tester,
      FakeAuthRepository(),
      savedToken: 'token-1',
      overrides: backend.overrides,
    );
    unawaited(container.read(routerProvider).push(Routes.addToWatchlist(1)));
    settle ? await tester.pumpAndSettle() : await tester.pump();
    await tester.pump();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  RadioListTile<int> option(WidgetTester tester, String name) =>
      tester.widget(find.widgetWithText(RadioListTile<int>, name));

  int? selectedId(WidgetTester tester) =>
      tester.widget<RadioGroup<int>>(find.byType(RadioGroup<int>)).groupValue;

  testWidgets('FR-WCH-05 varlık özeti, seçenekler ve ilk uygun liste', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('THYAO'), findsOneWidget);
    expect(find.text('318,40'), findsOneWidget);
    // Zaten bulunduğu liste seçilemez.
    expect(option(tester, 'Uzun vade').enabled, isFalse);
    expect(find.text('Listede var'), findsOneWidget);
    await tap(tester, find.text('Uzun vade'));
    expect(selectedId(tester), 6);
    expect(find.text('Favoriler listesine ekle'), findsOneWidget);
  });

  testWidgets('FR-WCH-05 seçilen listeye ekler ve geldiği sayfaya döner', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text('Kripto'));
    await tap(tester, find.text('Kripto listesine ekle'));
    expect(repository.added, [(7, 1)]);
    expect(find.text('THYAO, Kripto listesine eklendi'), findsOneWidget);
    expect(find.byType(AddToWatchlistScreen), findsNothing);
    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('FR-WCH-05 pasif varlık da eklenir', (tester) async {
    backend.instruments.instruments = [instrument(1, 'THYAO', active: false)];
    await open(tester);
    await tap(tester, find.text('Favoriler listesine ekle'));
    expect(repository.added, [(6, 1)]);
  });

  testWidgets('FR-WCH-05 iki kez basınca tek istek gider, form kilitlenir', (
    tester,
  ) async {
    await open(tester);
    final gate = repository.gate = Completer<void>();
    // İkinci dokunuş aynı karede: buton daha kapanmamıştır.
    await tester.tap(find.text('Favoriler listesine ekle'));
    await tester.tap(find.text('Favoriler listesine ekle'));
    await tester.pump();
    expect(find.text('Ekleniyor'), findsOneWidget);
    expect(option(tester, 'Kripto').enabled, isFalse);
    await tester.tap(find.text('Yeni liste'));
    await tester.pump();
    expect(find.byType(AlertDialog), findsNothing);
    gate.complete();
    await tester.pumpAndSettle();
    expect(repository.added, [(6, 1)]);
  });

  testWidgets('FR-WCH-05 bu arada eklenmişse mesaj butonun üstündedir, '
      'listeler yenilenir', (tester) async {
    await open(tester);
    repository.lists = [
      watchlist(6, 'Favoriler', ['BTC', 'THYAO']),
      watchlist(7, 'Kripto'),
    ];
    await tap(tester, find.text('Favoriler listesine ekle'));
    expect(
      find.widgetWithText(InfoBox, 'Bu varlık listede zaten var'),
      findsOneWidget,
    );
    expect(find.byType(SnackBar), findsNothing);
    expect(option(tester, 'Favoriler').enabled, isFalse);
    expect(find.text('Kripto listesine ekle'), findsOneWidget);
    expect(repository.listRequests, 2);
  });

  testWidgets('FR-WCH-05 cevap gelmezse yinelenmez, seçim değişince mesaj '
      'kalkar', (tester) async {
    await open(tester);
    repository.writeError = const ApiException(message: 'Ağ hatası');
    await tap(tester, find.text('Favoriler listesine ekle'));
    expect(
      find.text('Sunucudan cevap gelmedi. İşlem yapılmış olabilir.'),
      findsOneWidget,
    );
    expect(repository.listRequests, 2);
    await tester.pump(const Duration(minutes: 1));
    expect(repository.added, hasLength(1));
    await tap(tester, find.text('Kripto'));
    expect(find.byType(InfoBox), findsNothing);
  });

  testWidgets('FR-WCH-05 bütün listelerde varsa buton kapalı, "Yeni liste" '
      'açıktır', (tester) async {
    repository.lists = [
      watchlist(5, 'Uzun vade', ['THYAO']),
    ];
    await open(tester);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Listeye ekle'),
          )
          .onPressed,
      isNull,
    );
    await tap(tester, find.text('Yeni liste'));
    await tester.enterText(find.byType(TextField), 'Favoriler');
    await tap(tester, find.text('Listeyi oluştur'));
    expect(find.text('Favoriler listesine ekle'), findsOneWidget);
  });

  testWidgets('FR-WCH-05 yeni liste seçili olur', (tester) async {
    await open(tester);
    await tap(tester, find.text('Yeni liste'));
    await tester.enterText(find.byType(TextField), 'Temettü');
    await tap(tester, find.text('Listeyi oluştur'));
    expect(selectedId(tester), 101);
    expect(repository.added, isEmpty);
    // Mesaj, sıradaki adım olan butonun üstünü kapatırdı.
    expect(find.byType(SnackBar), findsNothing);
    await tap(tester, find.text('Temettü listesine ekle'));
    expect(repository.added, [(101, 1)]);
  });

  testWidgets('FR-WCH-05 hiç liste yoksa önce liste oluşturulur', (
    tester,
  ) async {
    repository.lists = [];
    await open(tester);
    expect(find.text('Henüz listen yok'), findsOneWidget);
    await tap(tester, find.text('Liste oluştur'));
    await tester.enterText(find.byType(TextField), 'Favoriler');
    await tap(tester, find.text('Listeyi oluştur'));
    expect(find.text('Favoriler listesine ekle'), findsOneWidget);
  });

  testWidgets('NFR-MOB-02 yükleniyor, hata ve "Tekrar dene"', (tester) async {
    final gate = repository.gate = Completer<void>();
    repository.error = const ApiException(message: 'Sunucuya ulaşılamadı');
    await open(tester, settle: false);
    expect(find.byType(LoadingView), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(ErrorView), findsOneWidget);
    repository.error = null;
    await tap(tester, find.text('Tekrar dene'));
    expect(find.text('Favoriler listesine ekle'), findsOneWidget);
  });
}
