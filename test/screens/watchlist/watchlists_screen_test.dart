// P08 – Takip ettiklerim ekranı testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/watchlist.dart';
import 'package:borsalig_mobile/screens/markets/instrument_detail_screen.dart';
import 'package:borsalig_mobile/screens/markets/markets_screen.dart';
import 'package:borsalig_mobile/screens/watchlist/watchlists_screen.dart';
import 'package:borsalig_mobile/widgets/app_tabs.dart';
import 'package:borsalig_mobile/widgets/app_text_field.dart';
import 'package:borsalig_mobile/widgets/empty_state.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/instrument_row.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/refresh_bar.dart';
import 'package:borsalig_mobile/widgets/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/fake_settings_storage.dart';
import '../../support/fake_watchlist_repository.dart';
import '../../support/pump_app.dart';
import '../../support/pump_session.dart';
import '../../support/test_users.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');
const _noAnswer = 'Sunucudan cevap gelmedi. İşlem yapılmış olabilir.';

void main() {
  late FakeBackend backend;
  late FakeWatchlistRepository repository;
  late GoRouter router;

  setUp(() {
    backend = FakeBackend();
    repository = backend.watchlists
      ..lists = [
        watchlist(5, 'Favoriler', ['AAPL', 'BTC', 'THYAO']),
        watchlist(6, 'Uzun vade', ['AKBNK']),
        watchlist(7, 'Boş liste'),
      ];
  });

  Future<void> open(
    WidgetTester tester, {
    FakeAuthRepository? auth,
    bool developerMode = false,
    Size size = normalPhone,
    bool settle = true,
  }) async {
    final container = await pumpSession(
      tester,
      auth ?? FakeAuthRepository(),
      savedToken: 'token-1',
      settings: FakeSettingsStorage(developerMode: developerMode),
      size: size,
      overrides: backend.overrides,
    );
    router = container.read(routerProvider);
    unawaited(router.push(Routes.watchlists));
    settle ? await tester.pumpAndSettle() : await tester.pump();
    await tester.pump();
  }

  List<String> symbols(WidgetTester tester) => [
    for (final row in tester.widgetList<InstrumentRow>(
      find.byType(InstrumentRow),
    ))
      row.symbol,
  ];

  /// Seçili sekmenin adı.
  String selected(WidgetTester tester) {
    final tabs = tester.widget<AppTabs>(find.byType(AppTabs));
    return tabs.labels[tabs.selected];
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> chooseEdit(WidgetTester tester, String action) async {
    await tap(tester, find.text('Listeyi düzenle'));
    await tap(tester, find.text(action));
  }

  Future<void> chooseRemove(WidgetTester tester, String symbol) async {
    await tap(tester, find.byTooltip('$symbol seçenekleri'));
    await tap(tester, find.text('Listeden çıkar'));
  }

  Future<void> swipe(WidgetTester tester, String symbol) async {
    await tester.drag(find.text(symbol), const Offset(-300, 0));
    // İstek beklerken satır çekili durur, `pumpAndSettle` yine de biter.
    await tester.pumpAndSettle();
  }

  String? nameError(WidgetTester tester) =>
      tester.widget<AppTextField>(find.byType(AppTextField)).errorText;

  group('Listeler', () {
    testWidgets('FR-WCH-02 her liste bir sekmedir, seçilenin varlıkları '
        'görünür', (tester) async {
      await open(tester);
      final tabs = tester.widget<AppTabs>(find.byType(AppTabs));
      expect(tabs.labels, ['Favoriler', 'Uzun vade', 'Boş liste']);
      expect(selected(tester), 'Favoriler');
      expect(find.text('3 varlık'), findsOneWidget);
      expect(symbols(tester), ['AAPL', 'BTC', 'THYAO']);
      expect(find.text('318,40'), findsOneWidget);

      await tap(tester, find.text('Uzun vade'));
      expect(selected(tester), 'Uzun vade');
      expect(find.text('1 varlık'), findsOneWidget);
      expect(symbols(tester), ['AKBNK']);
      expect(repository.listRequests, 1);
    });

    testWidgets('FR-WCH-02 pasif varlık rozetlidir, satır detayı açar', (
      tester,
    ) async {
      repository.lists = [
        Watchlist(
          id: 5,
          name: 'Favoriler',
          items: [itemOf(1, active: false), itemOf(2)],
        ),
      ];
      await open(tester);
      expect(find.widgetWithText(StatusBadge, 'Pasif'), findsOneWidget);
      await tap(tester, find.text('THYAO'));
      final detail = tester.widget<InstrumentDetailScreen>(
        find.byType(InstrumentDetailScreen),
      );
      expect(detail.id, 1);
    });

    testWidgets('FR-WCH-02 boş listede açıklama vardır, sıfır yazılır', (
      tester,
    ) async {
      await open(tester);
      await tap(tester, find.text('Boş liste'));
      expect(find.text('0 varlık'), findsOneWidget);
      expect(
        find.text("Bu listede varlık yok, Piyasalar'dan ekleyebilirsin"),
        findsOneWidget,
      );
      await tap(tester, find.text('Varlık ekle'));
      expect(find.byType(MarketsScreen), findsOneWidget);
      expect(find.byType(WatchlistsScreen), findsNothing);
    });

    testWidgets('FR-WCH-02 aşağı çekince yeniden okunur, hatada son liste '
        'kalır', (tester) async {
      await open(tester);
      repository.lists = [
        watchlist(5, 'Favoriler', ['AAPL']),
      ];
      final gate = repository.gate = Completer<void>();
      await tester.fling(find.text('AAPL'), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();
      expect(find.text('Fiyatlar yenileniyor'), findsOneWidget);
      expect(symbols(tester), ['AAPL', 'BTC', 'THYAO']);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(RefreshBar), findsNothing);
      expect(symbols(tester), ['AAPL']);

      repository.error = _offline;
      await tester.fling(find.text('AAPL'), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();
      expect(find.byType(StaleBar), findsOneWidget);
      expect(symbols(tester), ['AAPL']);
      expect(repository.listRequests, 3);
    });

    testWidgets('FR-WCH-02 ekran açıkken listeler 60 saniyede bir okunur', (
      tester,
    ) async {
      await open(tester);
      await tester.pump(const Duration(seconds: 58));
      expect(repository.listRequests, 1);
      await tester.pump(const Duration(seconds: 2));
      expect(repository.listRequests, 2);
    });

    testWidgets('NFR-MOB-02 yükleniyor, hata ve "Tekrar dene"', (tester) async {
      final gate = repository.gate = Completer<void>();
      repository.error = _offline;
      await open(tester, settle: false);
      expect(find.byType(LoadingView), findsOneWidget);
      expect(find.byType(AppTabs), findsNothing);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('Yeni liste'), findsNothing);

      repository.error = null;
      await tap(tester, find.text('Tekrar dene'));
      expect(symbols(tester), hasLength(3));
    });

    testWidgets('NFR-MOB-02 hiç liste yoksa tek buton vardır', (tester) async {
      repository.lists = [];
      await open(tester);
      expect(find.byType(EmptyState), findsOneWidget);
      expect(find.text('Henüz listen yok'), findsOneWidget);
      expect(find.text('Liste oluştur'), findsOneWidget);
      expect(find.byType(AppTabs), findsNothing);
      expect(find.text('Yeni liste'), findsNothing);
      expect(find.text('Varlık ekle'), findsNothing);
    });

    testWidgets('FR-MOB-13 geliştirici modunda 403 mesajı görünür', (
      tester,
    ) async {
      repository.error = const ApiException(
        status: 403,
        message: 'Bu işlem için yetkiniz yok',
        handledBySession: true,
      );
      await open(
        tester,
        auth: FakeAuthRepository(user: viewer),
        developerMode: true,
      );
      expect(find.byType(WatchlistsScreen), findsOneWidget);
      expect(find.text('Bu işlem için yetkiniz yok'), findsOneWidget);
    });
  });

  group('Ad penceresi', () {
    testWidgets('FR-WCH-01 yeni liste adı kırpılarak gider ve seçili olur', (
      tester,
    ) async {
      await open(tester);
      await tap(tester, find.text('Uzun vade'));
      await tap(tester, find.text('Yeni liste'));
      await tester.enterText(find.byType(TextField), '  Kripto ');
      await tap(tester, find.text('Listeyi oluştur'));
      expect(repository.created, ['Kripto']);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Liste oluşturuldu'), findsOneWidget);
      expect(selected(tester), 'Kripto');
      expect(find.text('0 varlık'), findsOneWidget);
    });

    testWidgets('FR-WCH-01 yeni liste okunana kadar açık olan liste '
        'görünür', (tester) async {
      await open(tester);
      await tap(tester, find.text('Uzun vade'));
      await tap(tester, find.text('Yeni liste'));
      await tester.enterText(find.byType(TextField), 'Kripto');
      final write = repository.gate = Completer<void>();
      await tap(tester, find.text('Listeyi oluştur'));
      // Oluşturma cevabı gelir, listenin yeniden okunması bekler.
      final gate = repository.gate = Completer<void>();
      write.complete();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(selected(tester), 'Uzun vade');
      gate.complete();
      await tester.pumpAndSettle();
      expect(selected(tester), 'Kripto');
    });

    testWidgets('FR-WCH-01 ilk liste boş durumdan oluşturulur', (tester) async {
      repository.lists = [];
      await open(tester);
      await tap(tester, find.text('Liste oluştur'));
      await tester.enterText(find.byType(TextField), 'Favoriler');
      await tap(tester, find.text('Listeyi oluştur'));
      expect(selected(tester), 'Favoriler');
      expect(find.text('Yeni liste'), findsOneWidget);
    });

    testWidgets('FR-WCH-01 boş ve uzun ad istek göndermez', (tester) async {
      await open(tester);
      await tap(tester, find.text('Yeni liste'));
      await tap(tester, find.text('Listeyi oluştur'));
      expect(find.text('Liste adı boş olamaz'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'a' * 51);
      await tap(tester, find.text('Listeyi oluştur'));
      expect(
        find.text('Liste adı en fazla 50 karakter olabilir'),
        findsOneWidget,
      );
      expect(repository.created, isEmpty);
    });

    testWidgets('FR-WCH-01 aynı ad hatası alanın altındadır, pencere açık '
        'kalır', (tester) async {
      await open(tester);
      await tap(tester, find.text('Yeni liste'));
      await tester.enterText(find.byType(TextField), 'Favoriler');
      await tap(tester, find.text('Listeyi oluştur'));
      expect(nameError(tester), 'Bu adla bir listeniz var');
      expect(find.byType(SnackBar), findsNothing);

      await tester.enterText(find.byType(TextField), 'Favoriler 2');
      await tap(tester, find.text('Listeyi oluştur'));
      expect(find.byType(AlertDialog), findsNothing);
      expect(selected(tester), 'Favoriler 2');
    });

    testWidgets('FR-WCH-01 backend\'in alan hatası alanın altındadır', (
      tester,
    ) async {
      await open(tester);
      repository.writeError = const ApiException(
        status: 400,
        message: 'Liste adı geçersiz karakter içeriyor',
        fieldErrors: {'name': 'Liste adı geçersiz karakter içeriyor'},
      );
      await tap(tester, find.text('Yeni liste'));
      await tester.enterText(find.byType(TextField), 'Kripto');
      await tap(tester, find.text('Listeyi oluştur'));
      expect(nameError(tester), 'Liste adı geçersiz karakter içeriyor');
    });

    testWidgets('FR-WCH-01 cevap beklenirken pencere kilitlidir, tek istek '
        'gider', (tester) async {
      await open(tester);
      await tap(tester, find.text('Yeni liste'));
      await tester.enterText(find.byType(TextField), 'Kripto');
      final gate = repository.gate = Completer<void>();
      // İkinci dokunuş aynı karede: buton daha kapanmamıştır.
      await tester.tap(find.text('Listeyi oluştur'));
      await tester.tap(find.text('Listeyi oluştur'));
      await tester.pumpAndSettle();
      for (final label in ['Listeyi oluştur', 'Vazgeç']) {
        await tester.tap(find.text(label), warnIfMissed: false);
      }
      // Dışarı dokunma ve geri tuşu da kapatmaz.
      await tester.tapAt(const Offset(10, 10));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      gate.complete();
      await tester.pumpAndSettle();
      expect(repository.created, ['Kripto']);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('FR-WCH-01 cevap gelmezse yinelenmez, listeler yeniden '
        'okunur', (tester) async {
      await open(tester);
      repository.writeError = _offline;
      await tap(tester, find.text('Yeni liste'));
      await tester.enterText(find.byType(TextField), 'Kripto');
      await tap(tester, find.text('Listeyi oluştur'));
      expect(nameError(tester), _noAnswer);
      expect(repository.listRequests, 2);
      await tester.pump(const Duration(minutes: 1));
      expect(repository.created, ['Kripto']);
    });

    testWidgets('FR-WCH-03 ad değişir, liste seçili kalır', (tester) async {
      await open(tester);
      await tap(tester, find.text('Uzun vade'));
      await chooseEdit(tester, 'Yeniden adlandır');
      expect(find.widgetWithText(TextField, 'Uzun vade'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Temettü');
      await tap(tester, find.text('Adı kaydet'));
      expect(repository.renamed, [(6, 'Temettü')]);
      expect(find.text('Listenin adı değişti'), findsOneWidget);
      expect(selected(tester), 'Temettü');
      expect(symbols(tester), ['AKBNK']);
    });

    testWidgets('FR-WCH-03 başka listenin adı verilemez, vazgeçilebilir', (
      tester,
    ) async {
      await open(tester);
      await chooseEdit(tester, 'Yeniden adlandır');
      await tester.enterText(find.byType(TextField), 'Uzun vade');
      await tap(tester, find.text('Adı kaydet'));
      expect(nameError(tester), 'Bu adla bir listeniz var');
      await tap(tester, find.text('Vazgeç'));
      expect(selected(tester), 'Favoriler');
    });
  });

  group('Liste silme', () {
    testWidgets('FR-WCH-04 vazgeçince istek yok, onaylayınca ilk liste '
        'seçilir', (tester) async {
      await open(tester);
      await tap(tester, find.text('Uzun vade'));
      await chooseEdit(tester, 'Sil');
      expect(find.text('Liste silinsin mi?'), findsOneWidget);
      expect(
        find.text(
          'Liste ve içindeki varlıklar listeden kalkar, varlıklar '
          'etkilenmez.',
        ),
        findsOneWidget,
      );
      await tap(tester, find.text('Vazgeç'));
      expect(repository.deleted, isEmpty);

      await chooseEdit(tester, 'Sil');
      await tap(tester, find.text('Listeyi sil'));
      expect(repository.deleted, [6]);
      expect(find.text('Liste silindi'), findsOneWidget);
      expect(selected(tester), 'Favoriler');
      expect(find.text('Uzun vade'), findsNothing);
    });

    testWidgets('FR-WCH-04 son liste silinince boş durum görünür', (
      tester,
    ) async {
      repository.lists = [watchlist(5, 'Favoriler')];
      await open(tester);
      await chooseEdit(tester, 'Sil');
      await tap(tester, find.text('Listeyi sil'));
      expect(find.text('Henüz listen yok'), findsOneWidget);
    });

    testWidgets('FR-WCH-04 silinirken menü kilitlidir, hatada mesaj görünür', (
      tester,
    ) async {
      await open(tester);
      await chooseEdit(tester, 'Sil');
      repository.writeError = _offline;
      final gate = repository.gate = Completer<void>();
      await tap(tester, find.text('Listeyi sil'));
      await tap(tester, find.text('Listeyi düzenle'));
      expect(find.text('Yeniden adlandır'), findsNothing);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text(_noAnswer), findsOneWidget);
      expect(repository.deleted, [5]);
      expect(selected(tester), 'Favoriler');
      expect(repository.listRequests, 2);
    });

    testWidgets('FR-WCH-04 başka cihazdan silinen seçili listenin yerine '
        'ilki görünür', (tester) async {
      await open(tester);
      await tap(tester, find.text('Uzun vade'));
      repository.lists = [
        for (final list in repository.lists)
          if (list.id != 6) list,
      ];
      await tester.fling(find.text('AKBNK'), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();
      expect(selected(tester), 'Favoriler');
      expect(symbols(tester), hasLength(3));
    });
  });

  group('Varlık çıkarma', () {
    testWidgets('FR-WCH-06 sola kaydırınca çıkar, onay sorulmaz', (
      tester,
    ) async {
      await open(tester);
      await swipe(tester, 'BTC');
      expect(repository.removed, [(5, 11)]);
      expect(find.byType(AlertDialog), findsNothing);
      expect(symbols(tester), ['AAPL', 'THYAO']);
      expect(find.text('2 varlık'), findsOneWidget);
      expect(find.text('BTC, Favoriler listesinden çıkarıldı'), findsOneWidget);
    });

    testWidgets('FR-WCH-06 sağa kaydırma çıkarmaz', (tester) async {
      await open(tester);
      await tester.drag(find.text('BTC'), const Offset(300, 0));
      await tester.pumpAndSettle();
      expect(repository.removed, isEmpty);
    });

    testWidgets('FR-WCH-06 menüden çıkarılır, "Geri al" yerine koyar', (
      tester,
    ) async {
      await open(tester);
      await chooseRemove(tester, 'BTC');
      expect(repository.removed, [(5, 11)]);
      expect(symbols(tester), ['AAPL', 'THYAO']);

      await tap(tester, find.text('Geri al'));
      expect(repository.added, [(5, 11)]);
      expect(symbols(tester), ['AAPL', 'BTC', 'THYAO']);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('FR-WCH-06 "Geri al" ekran kapandıktan sonra da ekler', (
      tester,
    ) async {
      await open(tester);
      await chooseRemove(tester, 'BTC');
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(WatchlistsScreen), findsNothing);
      await tap(tester, find.text('Geri al'));
      expect(repository.added, [(5, 11)]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('FR-WCH-06 "Geri al" hata alırsa mesaj görünür, liste '
        'yeniden okunur', (tester) async {
      await open(tester);
      await chooseRemove(tester, 'BTC');
      final before = repository.listRequests;
      // Bu arada başka cihazdan eklendi.
      repository.lists = [
        watchlist(5, 'Favoriler', ['AAPL', 'BTC', 'THYAO']),
      ];
      await tap(tester, find.text('Geri al'));
      expect(find.text('Bu varlık listede zaten var'), findsOneWidget);
      expect(symbols(tester), ['AAPL', 'BTC', 'THYAO']);
      expect(repository.listRequests, before + 1);
    });

    testWidgets('FR-WCH-06 cevap beklerken satır çekili durur, tek istek '
        'gider', (tester) async {
      await open(tester);
      final gate = repository.gate = Completer<void>();
      await swipe(tester, 'BTC');
      expect(find.text('Çıkarılıyor'), findsOneWidget);
      expect(symbols(tester), hasLength(3), reason: 'satır daha listede');
      await tester.dragFrom(
        tester.getCenter(find.text('Çıkarılıyor')),
        const Offset(-200, 0),
      );
      await tester.pumpAndSettle();
      gate.complete();
      await tester.pumpAndSettle();
      expect(repository.removed, [(5, 11)]);
      expect(symbols(tester), ['AAPL', 'THYAO']);
    });

    testWidgets('FR-WCH-06 menüden çıkarılırken satır ikinci isteği '
        'göndermez', (tester) async {
      await open(tester);
      final gate = repository.gate = Completer<void>();
      await chooseRemove(tester, 'BTC');
      await tap(tester, find.byTooltip('BTC seçenekleri'));
      expect(find.text('Listeden çıkar'), findsNothing);
      await swipe(tester, 'BTC');
      gate.complete();
      await tester.pumpAndSettle();
      expect(repository.removed, [(5, 11)]);
    });

    testWidgets('FR-WCH-06 hata alan satır yerine döner', (tester) async {
      await open(tester);
      final left = tester.getTopLeft(find.text('BTC')).dx;
      repository.writeError = _offline;
      await swipe(tester, 'BTC');
      expect(find.text(_noAnswer), findsOneWidget);
      expect(find.text('Geri al'), findsNothing);
      expect(symbols(tester), ['AAPL', 'BTC', 'THYAO']);
      expect(tester.getTopLeft(find.text('BTC')).dx, left);
      expect(repository.listRequests, 2);
    });

    testWidgets('FR-WCH-06 bu arada çıkarılmış varlıkta mesaj görünür, satır '
        'kalkar', (tester) async {
      await open(tester);
      repository.lists = [
        watchlist(5, 'Favoriler', ['AAPL', 'THYAO']),
      ];
      await chooseRemove(tester, 'BTC');
      expect(find.text('Bu varlık listede yok'), findsOneWidget);
      expect(symbols(tester), ['AAPL', 'THYAO']);
    });

    testWidgets('FR-WCH-06 oturum katmanının gösterdiği hata tekrar '
        'yazılmaz', (tester) async {
      await open(tester);
      repository.writeError = const ApiException(
        status: 403,
        message: 'Bu işlem için yetkiniz yok',
        handledBySession: true,
      );
      await chooseRemove(tester, 'BTC');
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  testWidgets('FR-WCH-02 çok ve uzun adlı listede seçilen sekme ekrana '
      'gelir', (tester) async {
    repository.lists = [
      for (var i = 0; i < 9; i++) watchlist(i, 'Liste $i'),
      watchlist(9, 'Uzun ' * 10),
    ];
    await open(tester, size: smallPhone);
    // Uzun ad diğer sekmeleri genişletmez.
    expect(tester.getSize(find.text('Liste 0')).width, lessThan(80));
    await tap(tester, find.text('Yeni liste'));
    await tester.enterText(find.byType(TextField), 'En yeni');
    await tap(tester, find.text('Listeyi oluştur'));
    expect(selected(tester), 'En yeni');
    final tab = tester.getRect(find.text('En yeni'));
    expect(tab.left, greaterThanOrEqualTo(0));
    expect(tab.right, lessThanOrEqualTo(smallPhone.width));
  });

  testWidgets('FR-WCH-04 sondaki liste silinince ilk sekme ekrana gelir', (
    tester,
  ) async {
    repository.lists = [for (var i = 0; i < 9; i++) watchlist(i, 'Liste $i')];
    await open(tester, size: smallPhone);
    await tester.drag(find.byType(AppTabs), const Offset(-1000, 0));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Liste 8'));
    expect(tester.getRect(find.text('Liste 0')).right, lessThan(0));
    await chooseEdit(tester, 'Sil');
    await tap(tester, find.text('Listeyi sil'));
    expect(selected(tester), 'Liste 0');
    expect(tester.getRect(find.text('Liste 0')).left, greaterThanOrEqualTo(0));
  });

  testWidgets('NFR-MOB-01 yatayda butonlar listeyle kayar', (tester) async {
    await open(tester, size: landscapePhone);
    expect(find.text('Yeni liste').hitTestable(), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -150));
    await tester.pumpAndSettle();
    expect(find.text('Yeni liste').hitTestable(), findsNothing);
  });
}
