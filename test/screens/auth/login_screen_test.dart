// P04 – Giriş ekranı testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/screens/auth/login_screen.dart';
import 'package:borsalig_mobile/screens/auth/register_screen.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/pump_session.dart';

const _wakingUp = 'Sunucu uyanıyor, bu 1–2 dakika sürebilir.';

void main() {
  late FakeAuthRepository repository;

  setUp(() => repository = FakeAuthRepository());

  Finder field(int index) => find.byType(TextFormField).at(index);
  String textOf(WidgetTester tester, int index) =>
      tester.widget<TextFormField>(field(index)).controller!.text;

  Future<void> fill(
    WidgetTester tester, {
    String email = 'elif@example.com',
    String password = 'ornek-sifre',
  }) async {
    await tester.enterText(field(0), email);
    await tester.enterText(field(1), password);
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(FilledButton, 'Giriş yap'));
    await tester.pumpAndSettle();
  }

  testWidgets('FR-AUTH-05 boş alanla istek gitmez', (tester) async {
    await pumpSession(tester, repository);
    await submit(tester);
    expect(find.text('E-posta boş olamaz'), findsOneWidget);
    expect(find.text('Şifre boş olamaz'), findsOneWidget);
    expect(repository.logins, isEmpty);

    // Alan düzeltilince hatası hemen kalkar.
    await tester.enterText(field(0), 'elif@example.com');
    await tester.pumpAndSettle();
    expect(find.text('E-posta boş olamaz'), findsNothing);
    expect(find.text('Şifre boş olamaz'), findsOneWidget);
  });

  testWidgets('FR-AUTH-05 başarılı giriş token\'ı yazar, Ana sayfa açılır', (
    tester,
  ) async {
    await pumpSession(tester, repository);
    await fill(tester, email: '  elif@example.com ', password: ' ornek ');
    await submit(tester);
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(await const FlutterSecureStorage().readAll(), {
      'auth_token': 'token-1',
    });
    final request = repository.logins.single;
    expect(request.email, 'elif@example.com', reason: 'boşluk atılır');
    expect(request.password, ' ornek ', reason: 'şifreye dokunulmaz');
  });

  testWidgets('FR-AUTH-05 klavyedeki bitti tuşu formu gönderir', (
    tester,
  ) async {
    await pumpSession(tester, repository);
    await fill(tester);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(repository.logins, hasLength(1));
  });

  /// Girişteki 401 form hatasıdır: ekran kapanmaz, sadece şifre silinir.
  Future<void> expectRejected(
    WidgetTester tester, {
    required String code,
    required String message,
  }) async {
    repository.error = ApiException(status: 401, code: code, message: message);
    await pumpSession(tester, repository);
    await fill(tester);
    await submit(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.widgetWithText(InfoBox, message), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(textOf(tester, 0), 'elif@example.com');
    expect(textOf(tester, 1), isEmpty);
  }

  testWidgets(
    'FR-AUTH-06 yanlış bilgilerin mesajı kutuda, form açık kalır',
    (tester) => expectRejected(
      tester,
      code: '1008',
      message: 'E-posta veya şifre hatalı',
    ),
  );

  testWidgets(
    'FR-AUTH-07 pasif hesabın mesajı kutuda, form açık kalır',
    (tester) =>
        expectRejected(tester, code: '1007', message: 'Hesabınız pasif'),
  );

  testWidgets('FR-MOB-03 ağ hatasında form dolu kalır, yeniden denenir', (
    tester,
  ) async {
    repository.error = const ApiException(message: 'Sunucuya ulaşılamadı');
    await pumpSession(tester, repository);
    await fill(tester);
    await submit(tester);
    expect(
      find.widgetWithText(InfoBox, 'Sunucuya ulaşılamadı'),
      findsOneWidget,
    );
    expect(textOf(tester, 1), 'ornek-sifre');

    repository.error = null;
    await submit(tester);
    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('FR-MOB-03 istek sürerken form kilitli, ikinci istek gitmez', (
    tester,
  ) async {
    repository.gate = Completer();
    await pumpSession(tester, repository);
    await fill(tester);
    await submit(tester);
    expect(find.text('Giriş yapılıyor'), findsOneWidget);
    await tester.tap(find.text('Giriş yapılıyor'));
    await tester.tap(find.text('Kayıt ol'));
    await tester.pumpAndSettle();
    expect(repository.logins, hasLength(1));
    expect(find.byType(RegisterScreen), findsNothing);
    expect(tester.widget<TextFormField>(field(0)).enabled, isFalse);

    expect(find.text(_wakingUp), findsNothing);
    await tester.pump(const Duration(seconds: 10));
    expect(find.text(_wakingUp), findsOneWidget);
    repository.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('FR-MOB-03 istek sürerken ekran kapanırsa hata olmaz', (
    tester,
  ) async {
    repository
      ..gate = Completer()
      ..error = const ApiException(message: 'Sunucuya ulaşılamadı');
    await pumpSession(tester, repository);
    await fill(tester);
    await submit(tester);
    await tester.pumpWidget(const SizedBox());
    repository.gate!.complete();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('NFR-MOB-04 şifre gizlidir, simgeyle gösterilir', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpSession(tester, repository);
    await fill(tester);
    EditableText password() => tester.widget(find.byType(EditableText).at(1));
    expect(password().obscureText, isTrue);
    await tester.tap(find.byTooltip('Şifreyi göster'));
    await tester.pumpAndSettle();
    expect(password().obscureText, isFalse);
    expect(find.byTooltip('Şifreyi gizle'), findsOneWidget);
    // Etiket alanla birlikte, bir kez okunur.
    expect(find.bySemanticsLabel('E-posta'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(EditableText).first).label,
      'E-posta',
    );
    semantics.dispose();
  });

  testWidgets('FR-AUTH-01 Kayıt ol bağlantısı açılır, Geri ile dönülür', (
    tester,
  ) async {
    await pumpSession(tester, repository);
    await tester.enterText(field(0), 'elif@example.com');
    await tester.tap(find.text('Kayıt ol'));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(textOf(tester, 0), 'elif@example.com', reason: 'form korunur');
  });
}
