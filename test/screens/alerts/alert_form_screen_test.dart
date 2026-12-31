// P08 – Alarm kur ekranı testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/screens/alerts/alert_form_screen.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/widgets/app_text_field.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_alert_repository.dart';
import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/pump_session.dart';
import '../../support/test_market_data.dart';

const _nextChange = 'Alarm, fiyat bir sonraki değiştiğinde denetlenir.';
const _closed = 'Piyasa kapalı, alarm genelde açılışı bekler.';

void main() {
  late FakeBackend backend;
  late FakeAlertRepository repository;

  setUp(() {
    backend = FakeBackend();
    repository = backend.alerts;
  });

  Future<void> open(WidgetTester tester, {bool settle = true}) async {
    final container = await pumpSession(
      tester,
      FakeAuthRepository(),
      savedToken: 'token-1',
      overrides: backend.overrides,
    );
    // THYAO, fiyatı 318,40.
    unawaited(container.read(routerProvider).push(Routes.newAlert(1)));
    settle ? await tester.pumpAndSettle() : await tester.pump();
    await tester.pump();
  }

  final submit = find.widgetWithText(FilledButton, 'Alarm kur');

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> send(WidgetTester tester, String target) async {
    await tester.enterText(find.byType(TextField), target);
    await tap(tester, submit);
  }

  testWidgets('FR-ALR-01 varlık özeti, seçili koşul ve boş hedef', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('THYAO'), findsOneWidget);
    expect(find.text('318,40'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
    await send(tester, '320');
    final request = repository.created.single;
    expect(request.toJson(), {
      'instrumentId': 1,
      'condition': 'ABOVE',
      'targetPrice': 320.0,
    });
    expect(find.text('Alarm kuruldu'), findsOneWidget);
    expect(find.byType(AlertFormScreen), findsNothing);
    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('FR-ALR-01 virgüllü ve noktalı hedef aynıdır', (tester) async {
    for (final text in ['318,40', '318.40']) {
      await open(tester);
      await tap(tester, find.text('Fiyat altına inince'));
      await send(tester, text);
    }
    expect(
      [for (final item in repository.created) item.targetPrice],
      [318.4, 318.4],
    );
    expect(repository.created.last.toJson()['condition'], 'BELOW');
  });

  testWidgets('FR-ALR-01 geçersiz hedef istek göndermez', (tester) async {
    await open(tester);
    for (final (text, message) in [
      ('', 'Hedef fiyat yaz'),
      ('0', 'Hedef fiyat en az 0,0001 olabilir'),
      ('1,23456', 'Hedef fiyat en fazla 10 tam ve 4 ondalık haneli olabilir'),
    ]) {
      await send(tester, text);
      expect(find.text(message), findsOneWidget);
    }
    expect(repository.created, isEmpty);
  });

  testWidgets('FR-ALR-05 koşul zaten sağlanıyorsa da uyarı yok, istek '
      'gider', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), '100');
    await tester.pumpAndSettle();
    expect(find.byType(InfoBox), findsOneWidget, reason: 'sadece genel not');
    await tap(tester, submit);
    expect(repository.created.single.targetPrice, 100);
    expect(find.text('Alarm kuruldu'), findsOneWidget);
  });

  testWidgets('FR-ALR-05 kapalı piyasada iki not birlikte görünür', (
    tester,
  ) async {
    await open(tester);
    expect(find.text(_nextChange), findsOneWidget);
    expect(find.text(_closed), findsNothing);
    backend.setBistOpen(false);
    await open(tester);
    expect(find.text(_nextChange), findsOneWidget);
    expect(find.text(_closed), findsOneWidget);
  });

  testWidgets('FR-ALR-05 piyasalar okunamazsa form yine açılır', (
    tester,
  ) async {
    backend.markets.error = const ApiException(message: 'Ağ hatası');
    await open(tester);
    expect(find.text(_nextChange), findsOneWidget);
    await send(tester, '320');
    expect(repository.created, hasLength(1));
  });

  testWidgets('FR-ALR-01 iki kez basınca tek istek gider, form kilitlenir', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), '320');
    final gate = repository.gate = Completer<void>();
    // İkinci dokunuş aynı karede: buton daha kapanmamıştır.
    await tester.tap(submit);
    await tester.tap(submit);
    await tester.pump();
    expect(find.text('Alarm kuruluyor'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    await tester.tap(find.text('Fiyat altına inince'));
    gate.complete();
    await tester.pumpAndSettle();
    expect(repository.created.single.condition.code, 'ABOVE');
  });

  testWidgets('FR-ALR-01 form açıkken pasifleşen varlığın 422 mesajı butonun '
      'üstündedir', (tester) async {
    await open(tester);
    backend.instruments.instruments = [instrument(1, 'THYAO', active: false)];
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    repository.writeError = const ApiException(
      status: 422,
      message: 'Bu varlık pasif, alarm kurulamaz',
    );
    await send(tester, '320');
    expect(
      find.widgetWithText(InfoBox, 'Bu varlık pasif, alarm kurulamaz'),
      findsOneWidget,
    );
    expect(find.text('320'), findsOneWidget, reason: 'yazılan kalır');
    // Koşul değişince eski mesaj kalkar.
    await tap(tester, find.text('Fiyat altına inince'));
    expect(find.text('Bu varlık pasif, alarm kurulamaz'), findsNothing);
  });

  testWidgets('FR-ALR-01 fiyat yenilemesi hata alınca yazılan hedef kalır', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), '320');
    final before = backend.instruments.detailRequests.length;
    backend.instruments.error = const ApiException(message: 'Ağ hatası');
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    expect(backend.instruments.detailRequests.length, greaterThan(before));
    expect(find.byType(ErrorView), findsNothing);
    expect(find.text('320'), findsOneWidget);
    expect(find.text('318,40'), findsOneWidget);
  });

  testWidgets('FR-ALR-01 backend\'in alan hatası alanın altındadır', (
    tester,
  ) async {
    await open(tester);
    repository.writeError = const ApiException(
      status: 400,
      message: 'Hedef fiyat geçersiz',
      fieldErrors: {'targetPrice': 'Hedef fiyat geçersiz'},
    );
    await send(tester, '320');
    expect(
      tester.widget<AppTextField>(find.byType(AppTextField)).errorText,
      'Hedef fiyat geçersiz',
    );
    expect(find.text('Hedef fiyat geçersiz'), findsOneWidget);
  });

  testWidgets('FR-ALR-01 cevap gelmezse yinelenmez', (tester) async {
    await open(tester);
    repository.writeError = const ApiException(message: 'Ağ hatası');
    await send(tester, '320');
    expect(
      find.text('Sunucudan cevap gelmedi. İşlem yapılmış olabilir.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(minutes: 1));
    expect(repository.created, hasLength(1));
  });

  testWidgets('NFR-MOB-02 yükleniyor, hata ve "Tekrar dene"', (tester) async {
    final gate = backend.instruments.gate = Completer<void>();
    backend.instruments.error = const ApiException(message: 'Ağ hatası');
    await open(tester, settle: false);
    expect(find.byType(LoadingView), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(ErrorView), findsOneWidget);
    backend.instruments.error = null;
    await tap(tester, find.text('Tekrar dene'));
    expect(submit, findsOneWidget);
  });
}
