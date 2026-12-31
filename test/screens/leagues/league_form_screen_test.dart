// P07 – Lig oluştur / düzenle ekranı testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/league.dart';
import 'package:borsalig_mobile/screens/leagues/date_time_field.dart';
import 'package:borsalig_mobile/screens/leagues/league_detail_screen.dart';
import 'package:borsalig_mobile/screens/leagues/league_form_screen.dart';
import 'package:borsalig_mobile/screens/leagues/leagues_screen.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/league_members_section.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/pump_session.dart';
import '../../support/test_league_data.dart';
import '../../support/test_market_data.dart';
import '../../support/test_users.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');

void main() {
  late FakeBackend backend;

  setUp(() => backend = FakeBackend());

  /// Formu Ligler'in veya lig detayının üstüne açar.
  Future<void> open(WidgetTester tester, {bool edit = false}) async {
    final container = await pumpSession(
      tester,
      FakeAuthRepository(),
      savedToken: 'token-1',
      overrides: backend.overrides,
    );
    final router = container.read(routerProvider)
      ..go(edit ? Routes.league(campusId) : Routes.leagues);
    await tester.pumpAndSettle();
    unawaited(
      router.push(edit ? Routes.editLeague(campusId) : Routes.newLeague),
    );
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.descendant(
    of: find
        .ancestor(of: find.text(label), matching: find.byType(Column))
        .first,
    matching: find.byType(TextField),
  );

  DateTimeField dateField(WidgetTester tester, String label) =>
      tester.widget(find.widgetWithText(DateTimeField, label));

  Finder tile(String code) => find.ancestor(
    of: find.textContaining(code),
    matching: find.byType(CheckboxListTile),
  );

  bool? isSelected(WidgetTester tester, String code) =>
      tester.widget<CheckboxListTile>(tile(code)).value;

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Seçicileri açmadan tarih verir, seçicilerin kendi testi aşağıdadır.
  Future<void> setTimes(
    WidgetTester tester,
    DateTime startAt,
    DateTime endAt,
  ) async {
    dateField(tester, 'Başlangıç').onChanged(startAt);
    dateField(tester, 'Bitiş').onChanged(endAt);
    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester, [String label = 'Lig oluştur']) =>
      tap(tester, find.widgetWithText(FilledButton, label));

  Future<void> fill(WidgetTester tester) async {
    await tester.enterText(field('Lig adı'), ' Kış Ligi ');
    await tester.enterText(field('Başlangıç bakiyesi'), '50000.50');
    await setTimes(tester, DateTime(2027, 1, 4, 10), DateTime(2027, 1, 29, 18));
    await tap(tester, tile('CRYPTO'));
    await tap(tester, tile('BIST'));
  }

  group('Kurma', () {
    testWidgets('FR-LGE-01 doldurulan form tek istek gönderir, yeni ligin '
        'detayı açılır', (tester) async {
      await open(tester);
      await fill(tester);
      expect(find.text('50000,50'), findsOneWidget);
      await submit(tester);

      final request = backend.leagues.created.single;
      expect((request.name, request.startingBalance), ('Kış Ligi', 50000.5));
      // Piyasalar seçim sırasıyla değil listedeki sırayla gider.
      expect(request.marketCodes, ['BIST', 'CRYPTO']);
      expect(request.startAt, DateTime(2027, 1, 4, 10));
      expect(request.endAt, DateTime(2027, 1, 29, 18));
      expect(find.text('Lig oluşturuldu'), findsOneWidget);
      final screen = tester.widget<LeagueDetailScreen>(
        find.byType(LeagueDetailScreen),
      );
      expect(screen.id, 501);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(LeaguesScreen), findsOneWidget);
      expect(find.byType(LeagueFormScreen), findsNothing);
    });

    testWidgets('FR-LGE-01 iki kez basınca tek istek gider', (tester) async {
      await open(tester);
      await fill(tester);
      final gate = backend.leagues.gate = Completer<void>();
      final button = find.widgetWithText(FilledButton, 'Lig oluştur');
      await tester.ensureVisible(button);
      // İkinci dokunuş aynı karede: buton daha kapanmamıştır.
      await tester.tap(button);
      await tester.tap(button);
      await tester.pump();
      expect(find.text('Lig oluşturuluyor'), findsOneWidget);
      await tester.tap(find.text('Lig oluşturuluyor'), warnIfMissed: false);
      await tester.pump();
      gate.complete();
      await tester.pumpAndSettle();
      expect(backend.leagues.created, hasLength(1));
    });

    testWidgets('FR-LGE-02 boş formda her alanın mesajı kendi altında, istek '
        'gitmez', (tester) async {
      await open(tester);
      await submit(tester);
      for (final message in [
        'Lig adı 3-50 karakter olmalı',
        'Başlangıç bakiyesi 1.000 ile 10.000.000 arasında olmalı',
        'Başlangıç zamanı seç',
        'Bitiş zamanı seç',
        'En az bir piyasa seç',
      ]) {
        expect(find.text(message), findsOneWidget, reason: message);
      }
      expect(backend.leagues.created, isEmpty);
      // Üç ondalık hane kendi mesajını verir.
      await tester.enterText(field('Başlangıç bakiyesi'), '1000,505');
      await tester.pump();
      expect(
        find.text('Başlangıç bakiyesi en fazla 2 ondalık haneli olabilir'),
        findsOneWidget,
      );
    });

    testWidgets('FR-LGE-02 bitiş başlangıçtan sonra ve en fazla bir yıl '
        'sonradır', (tester) async {
      await open(tester);
      await fill(tester);
      final start = DateTime(2027, 1, 4, 10);
      const early = 'Bitiş zamanı başlangıçtan sonra olmalı';
      const long = 'Lig en fazla bir yıl sürebilir';
      for (final (end, message) in [
        (start, early),
        (DateTime(2027, 1, 4, 9), early),
        (DateTime(2028, 1, 4, 10, 1), long),
      ]) {
        await setTimes(tester, start, end);
        expect(dateField(tester, 'Bitiş').errorText, isNull);
        await submit(tester);
        expect(dateField(tester, 'Bitiş').errorText, message);
        expect(find.text(message), findsOneWidget);
      }
      expect(backend.leagues.created, isEmpty);
      await setTimes(tester, start, DateTime(2028, 1, 4, 10));
      await submit(tester);
      expect(backend.leagues.created, hasLength(1));
    });

    testWidgets('FR-LGE-02 geçmiş başlangıç gönderilir, 400 mesajı alanın '
        'altındadır', (tester) async {
      await open(tester);
      await fill(tester);
      await setTimes(
        tester,
        DateTime(2020, 1, 1, 10),
        DateTime(2020, 2, 1, 10),
      );
      const message = 'Başlangıç zamanı gelecekte olmalı';
      backend.leagues.writeError = const ApiException(
        status: 400,
        message: message,
        fieldErrors: {'startAt': message},
      );
      await submit(tester);
      expect(backend.leagues.created, hasLength(1));
      expect(dateField(tester, 'Başlangıç').errorText, message);
      expect(find.byType(InfoBox), findsNothing);
      expect(find.text(' Kış Ligi '), findsOneWidget, reason: 'form dolu');
    });

    testWidgets('FR-LGE-02 alanla eşleşmeyen hata butonun üstündedir', (
      tester,
    ) async {
      await open(tester);
      await fill(tester);
      const message = 'Piyasa bulunamadı: CRYPTO';
      backend.leagues.writeError = const ApiException(
        status: 404,
        message: message,
      );
      await submit(tester);
      expect(find.widgetWithText(InfoBox, message), findsOneWidget);
    });

    testWidgets('FR-LGE-01 cevap gelmezse yinelenmez, belirsizlik yazılır', (
      tester,
    ) async {
      await open(tester);
      await fill(tester);
      backend.leagues.writeError = _offline;
      await submit(tester);
      expect(
        find.widgetWithText(
          InfoBox,
          "Sunucudan cevap gelmedi. İşlem yapılmış olabilir, Liglerim'e bak.",
        ),
        findsOneWidget,
      );
      await tester.pump(const Duration(minutes: 1));
      expect(backend.leagues.created, hasLength(1));
      expect(find.text(' Kış Ligi '), findsOneWidget);
    });

    testWidgets('FR-LGE-09 kurma formunda davet kodu ve üyeler yoktur', (
      tester,
    ) async {
      await open(tester);
      expect(find.byType(LeagueMembersSection), findsNothing);
    });

    testWidgets('NFR-MOB-02 piyasalar okunamazsa Tekrar dene', (tester) async {
      final gate = backend.markets.gate = Completer<void>();
      backend.markets.error = _offline;
      await open(tester);
      expect(find.byType(LoadingView), findsOneWidget);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(ErrorView), findsOneWidget);
      backend.markets.error = null;
      await tap(tester, find.text('Tekrar dene'));
      expect(tile('BIST'), findsOneWidget);
    });
  });

  group('Tarih ve saat', () {
    testWidgets('FR-LGE-02 önce Türkçe takvim, sonra 24 saatlik saat açılır', (
      tester,
    ) async {
      await open(tester);
      dateField(tester, 'Başlangıç').onChanged(DateTime(2027, 1, 4, 14, 30));
      await tester.pumpAndSettle();
      await tap(tester, find.text('04.01.2027 14:30'));
      expect(find.byType(DatePickerDialog), findsOneWidget);
      expect(find.text('Ocak 2027'), findsOneWidget);
      await tester.tap(find.text('15'));
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();

      expect(find.byType(TimePickerDialog), findsOneWidget);
      // 24 saatlik gösterimde öğleden önce / sonra seçimi yoktur.
      expect(find.text('ÖÖ'), findsNothing);
      expect(find.text('14'), findsWidgets);
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();
      expect(find.text('15.01.2027 14:30'), findsOneWidget);
      expect(
        dateField(tester, 'Başlangıç').value,
        DateTime(2027, 1, 15, 14, 30),
      );
    });

    testWidgets('FR-LGE-02 pencerelerden biri kapatılırsa alan değişmez', (
      tester,
    ) async {
      await open(tester);
      expect(find.text('Tarih ve saat seç'), findsNWidgets(2));
      await tap(tester, find.text('Tarih ve saat seç').first);
      await tester.tap(find.text('İptal'));
      await tester.pumpAndSettle();
      expect(find.text('Tarih ve saat seç'), findsNWidgets(2));

      dateField(tester, 'Başlangıç').onChanged(DateTime(2027, 1, 4, 10));
      await tester.pumpAndSettle();
      await tap(tester, find.text('04.01.2027 10:00'));
      await tester.tap(find.text('20'));
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('İptal'));
      await tester.pumpAndSettle();
      expect(find.text('04.01.2027 10:00'), findsOneWidget);
    });
  });

  group('Düzenleme', () {
    setUp(() {
      backend.leagues.leagues = [
        league(
          campusId,
          role: 'OWNER',
          markets: const [
            LeagueMarket(code: 'BIST', name: 'Borsa İstanbul'),
            LeagueMarket(code: 'OLD', name: 'Eski piyasa'),
          ],
        ),
      ];
    });

    testWidgets('INV-04 form dolu açılır, bakiye kilitli ve istekte yok', (
      tester,
    ) async {
      await open(tester, edit: true);
      expect(find.text('Ligi düzenle'), findsOneWidget);
      expect(find.text('04.01.2027 10:00'), findsOneWidget);
      expect(find.text('29.01.2027 18:00'), findsOneWidget);
      final balance = tester.widget<TextField>(field('Başlangıç bakiyesi'));
      expect(
        (balance.enabled, balance.controller!.text),
        (false, '100.000,00 ₺'),
      );
      expect(find.text('Değiştirilemez'), findsOneWidget);

      await tester.enterText(field('Lig adı'), 'Yeni ad');
      await submit(tester, 'Kaydet');
      final (id, request) = backend.leagues.updated.single;
      expect(id, campusId);
      expect(request.name, 'Yeni ad');
      expect(request.startingBalance, isNull);
      // Değişmeyen alanlar da gider.
      expect(request.startAt, DateTime(2027, 1, 4, 10));
      expect(request.marketCodes, ['BIST', 'OLD']);
      expect(find.text('Lig güncellendi'), findsOneWidget);
      expect(find.byType(LeagueFormScreen), findsNothing);
      expect(find.byType(LeagueDetailScreen), findsOneWidget);
    });

    testWidgets('FR-LGE-07 ligdeki pasif piyasa seçilidir, ligde olmayan '
        'pasif piyasa sunulmaz', (tester) async {
      backend.markets.markets = [
        ...markets,
        market('CLOSED', name: 'Kapanan piyasa', active: false),
      ];
      await open(tester, edit: true);
      expect(isSelected(tester, 'BIST'), isTrue);
      expect(isSelected(tester, 'NASDAQ'), isFalse);
      expect(isSelected(tester, 'OLD'), isTrue);
      expect(
        find.descendant(of: tile('OLD'), matching: find.text('Pasif')),
        findsOneWidget,
      );
      expect(find.text('Pasif'), findsOneWidget);
      expect(find.textContaining('CLOSED'), findsNothing);
    });

    testWidgets('FR-LGE-09 üye çıkarılınca kod yenilenir, yazılan ad kalır', (
      tester,
    ) async {
      await open(tester, edit: true);
      expect(find.text('KMP7X4QA'), findsOneWidget);
      expect(find.text('Üyeler (2)'), findsOneWidget);
      // Kurucunun kendi satırında "Çıkar" yoktur.
      expect(find.text('Çıkar'), findsOneWidget);
      await tester.enterText(field('Lig adı'), 'Yazdığım ad');
      await tester.pumpAndSettle();

      await tap(tester, find.text('Çıkar'));
      expect(find.text('Mert Yıldız çıkarılsın mı?'), findsOneWidget);
      expect(
        find.text(
          'Mert Yıldız ligden çıkarılır, portföyü silinir. '
          'Davet kodu yenilenir.',
        ),
        findsOneWidget,
      );
      await tap(tester, find.text('Üyeyi çıkar'));
      expect(backend.leagues.removed, [(campusId, 15)]);
      expect(find.text('Üye çıkarıldı'), findsOneWidget);
      expect(find.text('YENI2345'), findsOneWidget);
      expect(find.text('KMP7X4QA'), findsNothing);
      expect(find.text('Üyeler (1)'), findsOneWidget);
      expect(find.text('Yazdığım ad'), findsOneWidget);
    });

    testWidgets('FR-LGE-09 vazgeçince üye çıkarılmaz', (tester) async {
      await open(tester, edit: true);
      await tap(tester, find.text('Çıkar'));
      await tap(tester, find.text('Vazgeç'));
      expect(backend.leagues.removed, isEmpty);
    });

    testWidgets('FR-LGE-08 lig bu arada başladıysa 422 mesajı butonun üstünde, '
        '"Çıkar" kalkar', (tester) async {
      await open(tester, edit: true);
      const message = 'Lig başladı, ayarlar değiştirilemez';
      backend.leagues
        ..writeError = const ApiException(status: 422, message: message)
        ..replace(league(campusId, role: 'OWNER', status: 'ACTIVE'));
      await tester.enterText(field('Lig adı'), 'Yazdığım ad');
      await submit(tester, 'Kaydet');
      expect(find.widgetWithText(InfoBox, message), findsOneWidget);
      expect(find.text('Çıkar'), findsNothing);
      expect(find.text('Yazdığım ad'), findsOneWidget);
    });

    testWidgets('FR-LGE-09 çıkarma reddedilirse mesaj formdaki kutudadır', (
      tester,
    ) async {
      await open(tester, edit: true);
      const message = 'Lig başladı, üye çıkarılamaz';
      backend.leagues.writeError = const ApiException(
        status: 422,
        message: message,
      );
      await tap(tester, find.text('Çıkar'));
      await tap(tester, find.text('Üyeyi çıkar'));
      expect(find.widgetWithText(InfoBox, message), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('FR-LGE-07 cevap gelmeyen düzenlemede hata yazılır, form '
        'kalır', (tester) async {
      await open(tester, edit: true);
      backend.leagues.writeError = _offline;
      await submit(tester, 'Kaydet');
      expect(
        find.widgetWithText(InfoBox, 'Sunucuya ulaşılamadı'),
        findsOneWidget,
      );
      expect(backend.leagues.updated, hasLength(1));
    });

    testWidgets('FR-LGE-07 form açıkken silinen ligde Ligler\'e dönülür', (
      tester,
    ) async {
      await open(tester, edit: true);
      backend.leagues.leagues = [];
      await submit(tester, 'Kaydet');
      expect(find.byType(LeagueFormScreen), findsNothing);
      expect(find.byType(LeagueDetailScreen), findsNothing);
      expect(find.byType(LeaguesScreen), findsOneWidget);
      expect(find.text('Lig bulunamadı'), findsOneWidget);
    });

    testWidgets('FR-MOB-05 LEAGUE_CREATE kalkınca form kapanır', (
      tester,
    ) async {
      final repository = FakeAuthRepository();
      final container = await pumpSession(
        tester,
        repository,
        savedToken: 'token-1',
        overrides: backend.overrides,
      );
      unawaited(
        container.read(routerProvider).push(Routes.editLeague(campusId)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LeagueFormScreen), findsOneWidget);
      repository.user = viewer;
      await refreshPermissions(tester, container);
      expect(find.byType(LeagueFormScreen), findsNothing);
      expect(find.text('Bu sayfaya erişim yetkin yok'), findsOneWidget);
    });
  });
}
