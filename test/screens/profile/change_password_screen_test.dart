// P10 – Şifre değiştirme ekranı testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/screens/profile/change_password_screen.dart';
import 'package:borsalig_mobile/screens/profile/profile_screen.dart';
import 'package:borsalig_mobile/widgets/app_text_field.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/pump_session.dart';

void main() {
  late FakeAuthRepository repository;
  late ProviderContainer container;

  setUp(() => repository = FakeAuthRepository());

  Finder field(String label) => find.byWidgetPredicate(
    (widget) => widget is AppTextField && widget.label == label,
  );

  final submitButton = find.widgetWithText(FilledButton, 'Şifreyi değiştir');

  Future<void> open(WidgetTester tester) async {
    container = await pumpSession(tester, repository, savedToken: 'token-1');
    final router = container.read(routerProvider);
    unawaited(router.push(Routes.profile));
    unawaited(router.push(Routes.changePassword));
    await tester.pumpAndSettle();
  }

  Future<void> fill(
    WidgetTester tester, {
    String old = 'eski-sifre',
    String password = 'yeni-sifre',
    String? repeat,
  }) async {
    await tester.enterText(field('Eski şifre'), old);
    await tester.enterText(field('Yeni şifre'), password);
    await tester.enterText(field('Yeni şifre (tekrar)'), repeat ?? password);
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.tap(submitButton);
    await tester.pumpAndSettle();
  }

  void expectFieldError(String label, String message) => expect(
    find.descendant(of: field(label), matching: find.text(message)),
    findsOneWidget,
  );

  List<String> values(WidgetTester tester) => [
    for (final text in tester.widgetList<EditableText>(
      find.byType(EditableText),
    ))
      text.controller.text,
  ];

  testWidgets('FR-AUTH-14 kurala uymayan alanla istek gitmez', (tester) async {
    await open(tester);
    await fill(tester, old: '', password: 'kısa');
    await submit(tester);
    expectFieldError('Eski şifre', 'Eski şifre boş olamaz');
    expectFieldError('Yeni şifre', 'Şifre en az 8 karakter olmalı');

    await fill(tester, repeat: 'yeni-sifre ');
    await submit(tester);
    expectFieldError('Yeni şifre (tekrar)', 'Şifreler aynı değil');
    expect(repository.passwords, isEmpty);
  });

  testWidgets('FR-AUTH-14 kısa eski şifre ve boşluklar olduğu gibi gider, '
      'başarıda Profil\'e dönülür', (tester) async {
    await open(tester);
    await fill(tester, old: ' a ', password: ' yeni sifre ');
    await submit(tester);
    expect(repository.passwords, [
      (oldPassword: ' a ', newPassword: ' yeni sifre '),
    ]);
    expect(find.text('Şifren değiştirildi'), findsOneWidget);
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.byType(ChangePasswordScreen), findsNothing);
    expect(container.read(authProvider), isA<SignedIn>());
  });

  testWidgets('FR-AUTH-14 yanlış eski şifre alanın altında yazar, oturum '
      'açık kalır', (tester) async {
    await open(tester);
    repository.profileError = const ApiException(
      status: 422,
      code: '1004',
      message: 'Eski şifre yanlış',
    );
    await fill(tester);
    await submit(tester);
    expectFieldError('Eski şifre', 'Eski şifre yanlış');
    expect(find.byType(InfoBox), findsNothing);
    expect(container.read(authProvider), isA<SignedIn>());
    expect(values(tester), ['eski-sifre', 'yeni-sifre', 'yeni-sifre']);

    // Düzeltilip yeniden gönderilince eski hata kalkar.
    repository.profileError = null;
    await submit(tester);
    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  testWidgets('FR-AUTH-14 backend\'in alan hatası ilgili alanın altında', (
    tester,
  ) async {
    await open(tester);
    repository.profileError = const ApiException(
      status: 400,
      message: 'Şifre çok uzun',
      fieldErrors: {'newPassword': 'Şifre çok uzun'},
    );
    await fill(tester);
    await submit(tester);
    expectFieldError('Yeni şifre', 'Şifre çok uzun');
  });

  testWidgets('FR-AUTH-14 cevap gelmezse yinelenmez, alanlar dolu kalır', (
    tester,
  ) async {
    await open(tester);
    repository.profileError = const ApiException(
      message: 'Sunucuya ulaşılamadı',
    );
    await fill(tester);
    await submit(tester);
    await tester.pump(const Duration(minutes: 1));
    expect(
      find.widgetWithText(
        InfoBox,
        'Sunucudan cevap gelmedi. İşlem yapılmış olabilir.',
      ),
      findsOneWidget,
    );
    expect(repository.passwords, hasLength(1));
    expect(values(tester), ['eski-sifre', 'yeni-sifre', 'yeni-sifre']);
  });

  testWidgets('FR-AUTH-14 oturumun gösterdiği hata formda yinelenmez', (
    tester,
  ) async {
    await open(tester);
    repository.profileError = const ApiException(
      status: 403,
      message: 'Bu işlem için yetkiniz yok',
      handledBySession: true,
    );
    await fill(tester);
    await submit(tester);
    expect(repository.passwords, hasLength(1));
    expect(find.byType(InfoBox), findsNothing);
    expect(submitButton, findsOneWidget);
  });

  testWidgets('FR-AUTH-14 butona iki kez basılınca tek istek gider', (
    tester,
  ) async {
    await open(tester);
    await fill(tester);
    final gate = repository.gate = Completer<void>();
    await tester.tap(submitButton);
    await tester.tap(submitButton);
    await tester.pump();
    expect(find.text('Şifre değiştiriliyor'), findsOneWidget);
    await tester.tap(find.byType(FilledButton), warnIfMissed: false);
    gate.complete();
    await tester.pumpAndSettle();
    expect(repository.passwords, hasLength(1));
  });

  testWidgets('NFR-MOB-04 üç alan da gizlidir, zil yoktur', (tester) async {
    await open(tester);
    bool isHidden(EditableText text) => text.obscureText;
    expect(
      tester.widgetList<EditableText>(find.byType(EditableText)).map(isHidden),
      [true, true, true],
    );
    expect(find.byTooltip('Şifreyi göster'), findsNWidgets(3));
    expect(
      find.descendant(
        of: find.byType(ChangePasswordScreen),
        matching: find.byIcon(Icons.notifications_outlined),
      ),
      findsNothing,
    );
  });
}
