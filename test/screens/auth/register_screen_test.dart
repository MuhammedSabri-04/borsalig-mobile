// P04 – Kayıt ekranı testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/screens/auth/login_screen.dart';
import 'package:borsalig_mobile/screens/auth/register_screen.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/widgets/app_text_field.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/pump_session.dart';

void main() {
  late FakeAuthRepository repository;

  setUp(() => repository = FakeAuthRepository());

  Finder field(String label) => find.widgetWithText(AppTextField, label);

  Future<ProviderContainer> open(WidgetTester tester) async {
    final container = await pumpSession(tester, repository);
    await tester.tap(find.text('Kayıt ol'));
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> fill(
    WidgetTester tester, {
    String name = 'Elif Demir',
    String email = 'elif@example.com',
    String password = 'ornek-sifre',
  }) async {
    await tester.enterText(field('Görünen ad'), name);
    await tester.enterText(field('E-posta'), email);
    await tester.enterText(field('Şifre'), password);
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(FilledButton, 'Kayıt ol'));
    await tester.pumpAndSettle();
  }

  /// Hata, [label] alanının altında mı?
  void expectFieldError(String label, String message) => expect(
    find.descendant(of: field(label), matching: find.text(message)),
    findsOneWidget,
  );

  testWidgets('FR-AUTH-04 kurala uymayan alanla istek gitmez', (tester) async {
    await open(tester);
    await fill(tester, name: ' ', email: 'elif', password: 'kısa');
    await submit(tester);
    expectFieldError('Görünen ad', 'Görünen ad boş olamaz');
    expectFieldError('E-posta', 'Geçerli bir e-posta yaz');
    expectFieldError('Şifre', 'Şifre en az 8 karakter olmalı');

    await fill(tester, password: 'ş' * 37);
    await submit(tester);
    expectFieldError('Şifre', 'Şifre çok uzun (en fazla 72 bayt)');
    expect(repository.registrations, isEmpty);

    await fill(tester, password: 'ş' * 36);
    await submit(tester);
    expect(repository.registrations, hasLength(1));
  });

  testWidgets('FR-AUTH-01 başarılı kayıt giriş istemeden Ana sayfa açar', (
    tester,
  ) async {
    final container = await open(tester);
    await fill(tester, name: ' Elif Demir ', email: ' elif@example.com ');
    await submit(tester);
    expect(find.byType(DashboardScreen), findsOneWidget);
    final request = repository.registrations.single;
    expect(request.displayName, 'Elif Demir');
    expect(request.email, 'elif@example.com');
    expect(await const FlutterSecureStorage().readAll(), {
      'auth_token': 'token-1',
    });
    // Kayıt, Login'in üstüne açılmıştı. Geri tuşu oraya dönmez.
    expect(container.read(routerProvider).canPop(), isFalse);
    expect(find.byType(LoginScreen, skipOffstage: false), findsNothing);
  });

  testWidgets('FR-AUTH-03 kayıtlı e-posta mesajı alanın altındadır', (
    tester,
  ) async {
    repository.error = const ApiException(
      status: 409,
      code: '1002',
      message: 'Bu e-posta kayıtlı',
    );
    await open(tester);
    await fill(tester);
    await submit(tester);
    expectFieldError('E-posta', 'Bu e-posta kayıtlı');
    expect(find.byType(InfoBox), findsNothing);
    expect(find.byType(RegisterScreen), findsOneWidget);
  });

  testWidgets('FR-AUTH-04 backend\'in alan hataları kendi alanındadır', (
    tester,
  ) async {
    repository.error = const ApiException(
      status: 400,
      message: 'birleşik metin',
      fieldErrors: {'displayName': 'Ad uygun değil', 'password': 'Şifre zayıf'},
    );
    await open(tester);
    await fill(tester);
    await submit(tester);
    expectFieldError('Görünen ad', 'Ad uygun değil');
    expectFieldError('Şifre', 'Şifre zayıf');
    expect(find.byType(InfoBox), findsNothing);

    repository.error = const ApiException(
      status: 400,
      message: 'İstek gövdesi okunamadı',
    );
    await submit(tester);
    expect(
      find.widgetWithText(InfoBox, 'İstek gövdesi okunamadı'),
      findsOneWidget,
    );
    expect(find.text('Şifre zayıf'), findsNothing);
  });

  testWidgets('FR-AUTH-01 cevap gelmezse istek yinelenmez, form dolu kalır', (
    tester,
  ) async {
    repository
      ..gate = Completer()
      ..error = const ApiException(message: 'Sunucuya ulaşılamadı');
    await open(tester);
    await fill(tester);
    await submit(tester);
    await tester.tap(find.text('Kayıt yapılıyor'));
    await tester.pump(const Duration(seconds: 150));
    repository.gate!.complete();
    await tester.pumpAndSettle();
    expect(repository.registrations, hasLength(1));
    expect(
      find.widgetWithText(InfoBox, 'Sunucuya ulaşılamadı'),
      findsOneWidget,
    );
    expect(find.text('Elif Demir'), findsOneWidget);
    expect(find.text('elif@example.com'), findsOneWidget);
  });

  testWidgets('FR-AUTH-01 Giriş yap bağlantısı Login\'e döner', (tester) async {
    await open(tester);
    await tester.tap(find.widgetWithText(TextButton, 'Giriş yap'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(RegisterScreen), findsNothing);
  });
}
