// P13 – Piyasa yönetimi: Piyasa olayı sekmesi testleri
import 'dart:async';

import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/screens/management/market_event_tab.dart';
import 'package:borsalig_mobile/widgets/action_bar.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/fake_simulator_repository.dart';
import '../../support/pump_app.dart';
import '../../support/pump_session.dart';
import '../../support/test_market_data.dart';
import '../../support/test_users.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');
const _noAnswer = 'Sunucudan cevap gelmedi. İşlem yapılmış olabilir.';
const _running = "Simülatör çalışıyor (5 sn'de bir)";
const _paused = 'Simülatör durduruldu';

final _user = User(
  id: marketManager.id,
  email: marketManager.email,
  displayName: marketManager.displayName,
  roleCode: marketManager.roleCode,
  permissions: const {Permissions.marketEventTrigger},
);

void main() {
  late FakeBackend backend;
  late FakeSimulatorRepository repository;

  setUp(() {
    backend = FakeBackend();
    repository = backend.simulator;
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> open(
    WidgetTester tester, {
    Size size = normalPhone,
    double textScale = 1,
  }) async {
    final container = await pumpSession(
      tester,
      FakeAuthRepository(user: _user),
      savedToken: 'token-1',
      size: size,
      textScale: textScale,
      overrides: backend.overrides,
    );
    unawaited(container.read(routerProvider).push(Routes.marketManagement));
    await tester.pumpAndSettle();
  }

  final apply = find.widgetWithText(FilledButton, 'Uygula');
  final percent = find.byType(TextFormField);
  Finder inDialog(String text) =>
      find.descendant(of: find.byType(AlertDialog), matching: find.text(text));
  Finder inBox(String text) =>
      find.descendant(of: find.byType(InfoBox), matching: find.text(text));
  Finder inTab(String text) => find.descendant(
    of: find.byType(MarketEventTab),
    matching: find.text(text),
  );

  String percentText(WidgetTester tester) =>
      tester.widget<TextFormField>(percent).controller!.text;

  Future<void> choose(WidgetTester tester, String option) async {
    await tap(tester, find.text('Seç'));
    await tap(tester, find.text(option).last);
  }

  /// Bankacılık sektörüne yüzde 5 düşüş, onay beklenir.
  Future<void> submitDrop(WidgetTester tester) async {
    await tap(tester, find.text('Sektör'));
    await choose(tester, 'Bankacılık');
    await tap(tester, find.text('Düşüş'));
    await tester.enterText(percent, '5');
    await tap(tester, apply);
  }

  testWidgets('FR-SIM-08 hedef seçilmeden ve yüzde yazılmadan istek '
      'gitmez', (tester) async {
    await open(tester);
    await tap(tester, apply);
    expect(inTab('Piyasa seç'), findsOneWidget);
    expect(inTab('Yüzde yaz'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);

    await tap(tester, find.text('Sektör'));
    expect(inTab('Piyasa seç'), findsNothing);
    await tester.enterText(percent, '50,01');
    await tap(tester, apply);
    expect(inTab('Sektör seç'), findsOneWidget);
    expect(inTab('Yüzde en fazla 50 olabilir'), findsOneWidget);
    expect(repository.events, isEmpty);
  });

  testWidgets('NFR-MOB-01 alçak ekranda hatalı alan butonun arkasında '
      'kalmaz', (tester) async {
    // Bölünmüş ekran gibi: buton altta sabit, yüzde alanı arkasında başlar.
    await open(tester, size: const Size(360, 540), textScale: 1.3);
    await choose(tester, 'Borsa İstanbul');
    await tester.ensureVisible(find.text('Durdur'));
    await tester.pumpAndSettle();
    final bar = tester.getRect(find.byType(ActionBar));
    expect(tester.getRect(percent).bottom, greaterThan(bar.top));
    await tap(tester, apply);
    final error = tester.getRect(inTab('Yüzde yaz'));
    expect(error.bottom, lessThanOrEqualTo(bar.top));
  });

  testWidgets('FR-SIM-08 düşüş onaydan sonra eksi yüzdeyle bir kez gider, '
      'yüzde boşalır, hedef kalır', (tester) async {
    await open(tester);
    await submitDrop(tester);
    expect(inDialog('Olay uygulansın mı?'), findsOneWidget);
    expect(
      inDialog(
        'Bankacılık sektöründeki bütün varlıkların fiyatı %−5 değişecek.',
      ),
      findsOneWidget,
    );
    expect(repository.events, isEmpty, reason: 'onay bekleniyor');
    await tap(tester, inDialog('Uygula'));
    expect(repository.events.single.toJson(), {
      'targetType': 'SECTOR',
      'targetId': 2,
      'percent': -5.0,
    });
    expect(
      find.text('Piyasa olayı uygulandı, 2 varlığın fiyatı değişti'),
      findsOneWidget,
    );
    expect(percentText(tester), isEmpty);
    expect(inTab('Bankacılık'), findsOneWidget);
  });

  testWidgets('FR-SIM-08 artış artı yüzdeyle gider, hedefte varlık yoksa '
      'öyle yazar', (tester) async {
    repository.affected = 0;
    await open(tester);
    await choose(tester, 'Borsa İstanbul');
    await tester.enterText(percent, '2,5');
    await tap(tester, apply);
    expect(
      inDialog(
        'Borsa İstanbul piyasasındaki bütün varlıkların fiyatı %+2,5 '
        'değişecek.',
      ),
      findsOneWidget,
    );
    await tap(tester, inDialog('Uygula'));
    expect(repository.events.single.toJson(), {
      'targetType': 'MARKET',
      'targetId': markets.first.id,
      'percent': 2.5,
    });
    expect(
      find.text('Hedefte aktif varlık yok, fiyat değişmedi'),
      findsOneWidget,
    );
  });

  testWidgets('FR-SIM-08 onayda vazgeçince istek gitmez, form dolu '
      'kalır', (tester) async {
    await open(tester);
    await submitDrop(tester);
    await tap(tester, inDialog('Vazgeç'));
    expect(repository.events, isEmpty);
    expect(percentText(tester), '5');
    expect(inTab('Bankacılık'), findsOneWidget);
  });

  testWidgets('FR-SIM-08 piyasa ile sektör değişince hedef sıfırlanır, yüzde '
      'kalır', (tester) async {
    await open(tester);
    await choose(tester, 'Borsa İstanbul');
    await tester.enterText(percent, '7');
    await tap(tester, find.text('Sektör'));
    expect(find.text('Seç'), findsOneWidget);
    expect(percentText(tester), '7');
    await tap(tester, find.text('Piyasa'));
    expect(find.text('Seç'), findsOneWidget);
  });

  testWidgets('FR-SIM-08 cevap gelmezse mesaj görünür, ikinci istek gitmez, '
      'form dolu kalır', (tester) async {
    repository.writeError = _offline;
    await open(tester);
    await submitDrop(tester);
    await tap(tester, inDialog('Uygula'));
    await tester.pump(const Duration(minutes: 1));
    expect(inBox(_noAnswer), findsOneWidget);
    expect(repository.events, hasLength(1));
    expect(percentText(tester), '5');
  });

  testWidgets('FR-SIM-08 backend\'in alan hatası yüzdenin altındadır', (
    tester,
  ) async {
    repository.writeError = const ApiException(
      status: 400,
      message: 'Yüzde hatalı',
      fieldErrors: {'percent': 'Yüzde hatalı'},
    );
    await open(tester);
    await submitDrop(tester);
    await tap(tester, inDialog('Uygula'));
    expect(inTab('Yüzde hatalı'), findsOneWidget);
    expect(find.byType(InfoBox), findsNothing);
  });

  testWidgets('FR-SIM-08 istek sürerken form kilitlidir, tek istek '
      'gider', (tester) async {
    repository.writeGate = Completer();
    await open(tester);
    await submitDrop(tester);
    await tap(tester, inDialog('Uygula'));
    expect(find.text('Uygulanıyor'), findsOneWidget);
    await tester.tap(find.text('Uygulanıyor'), warnIfMissed: false);
    await tester.tap(find.text('Piyasa'));
    await tester.pumpAndSettle();
    expect(inTab('Bankacılık'), findsOneWidget, reason: 'hedef değişmedi');
    repository.writeGate!.complete();
    await tester.pumpAndSettle();
    expect(repository.events, hasLength(1));
  });

  testWidgets('FR-SIM-09 "Durdur" ve "Başlat" onay istemez, durum işlemin '
      'cevabından gelir', (tester) async {
    await open(tester);
    expect(find.text(_running), findsOneWidget);
    await tap(tester, find.text('Durdur'));
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text(_paused), findsOneWidget);
    await tap(tester, find.text('Başlat'));
    expect(find.text(_running), findsOneWidget);
    expect((repository.pauses, repository.resumes), (1, 1));
    expect(repository.statusRequests, 1, reason: 'yeniden okunmadı');
  });

  testWidgets('FR-SIM-10 iki kez dokununca tek istek gider', (tester) async {
    repository.writeGate = Completer();
    await open(tester);
    await tap(tester, find.text('Durdur'));
    await tester.tap(find.text('Durdur'), warnIfMissed: false);
    await tester.pump();
    repository.writeGate!.complete();
    await tester.pumpAndSettle();
    expect(repository.pauses, 1);
    expect(find.text(_paused), findsOneWidget);
  });

  testWidgets('FR-SIM-09 durdurma hata alırsa mesaj görünür, durum '
      'değişmez', (tester) async {
    repository.writeError = _offline;
    await open(tester);
    await tap(tester, find.text('Durdur'));
    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.text(_noAnswer),
      ),
      findsOneWidget,
    );
    expect(find.text(_running), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Durdur'), findsOneWidget);
  });

  testWidgets('FR-SIM-10 durum okunamazsa satırında "Tekrar dene" çıkar, '
      'form çalışır', (tester) async {
    repository.error = _offline;
    await open(tester);
    expect(inTab(_offline.message), findsOneWidget);
    expect(find.text('Durdur'), findsNothing);
    await submitDrop(tester);
    await tap(tester, inDialog('Uygula'));
    expect(repository.events, hasLength(1));

    repository.error = null;
    await tap(tester, find.text('Tekrar dene'));
    expect(find.text(_running), findsOneWidget);
  });

  testWidgets('NFR-MOB-02 hedefler okunamazsa yerinde "Tekrar dene" '
      'çıkar', (tester) async {
    backend.markets.error = _offline;
    await open(tester);
    expect(inTab(_offline.message), findsOneWidget);
    expect(find.text(_running), findsOneWidget);
    backend.markets.error = null;
    await tap(tester, find.text('Tekrar dene'));
    await choose(tester, 'Borsa İstanbul');
    expect(inTab('Borsa İstanbul'), findsOneWidget);
  });
}
