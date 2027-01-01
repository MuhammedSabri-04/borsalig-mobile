// P10 – Profil ekranı testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/screens/auth/login_screen.dart';
import 'package:borsalig_mobile/screens/profile/change_password_screen.dart';
import 'package:borsalig_mobile/screens/profile/profile_screen.dart';
import 'package:borsalig_mobile/widgets/app_text_field.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/info_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/pump_session.dart';
import '../../support/test_users.dart';

void main() {
  late FakeAuthRepository repository;
  late ProviderContainer container;

  setUp(() => repository = FakeAuthRepository());

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Uygulamanın kendi yolundan: Menü → Profil.
  Future<void> open(WidgetTester tester) async {
    container = await pumpSession(tester, repository, savedToken: 'token-1');
    await tap(tester, find.text('Menü'));
    await tap(tester, find.text('Profil'));
    expect(find.byType(ProfileScreen), findsOneWidget);
  }

  final name = find.byType(TextFormField);
  final save = find.widgetWithText(FilledButton, 'Kaydet');

  /// Alanda yazan ad. Kutudaki metin yazı değil, düzenlenen değerdir.
  String fieldText(WidgetTester tester) =>
      tester.widget<EditableText>(find.byType(EditableText)).controller.text;

  Future<void> saveName(WidgetTester tester, String value) async {
    await tester.enterText(name, value);
    await tap(tester, save);
  }

  testWidgets('FR-AUTH-12 ad, e-posta ve rol okunur', (tester) async {
    await open(tester);
    expect(fieldText(tester), investor.displayName);
    final rows = tester.widgetList<InfoRow>(find.byType(InfoRow));
    expect(
      [for (final row in rows) (row.label, row.value)],
      [('E-posta', investor.email), ('Rol', 'Yatırımcı')],
    );
  });

  testWidgets('FR-AUTH-13 kaydedilen ad Menü\'de hemen görünür', (
    tester,
  ) async {
    await open(tester);
    final meRequests = repository.meRequests.length;
    await saveName(tester, '  Elif Yılmaz ');
    expect(repository.names, ['Elif Yılmaz']);
    expect(find.text('Adın güncellendi'), findsOneWidget);
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(fieldText(tester), 'Elif Yılmaz');
    expect(repository.meRequests, hasLength(meRequests));

    await tap(tester, find.byTooltip('Geri'));
    expect(find.text('Elif Yılmaz · Yatırımcı'), findsOneWidget);
  });

  testWidgets('FR-AUTH-13 boş ve 51 karakterlik ad gönderilmez', (
    tester,
  ) async {
    await open(tester);
    await saveName(tester, '   ');
    expect(find.text('Görünen ad boş olamaz'), findsOneWidget);
    await saveName(tester, 'a' * 51);
    expect(
      find.text('Görünen ad en fazla 50 karakter olabilir'),
      findsOneWidget,
    );
    expect(repository.names, isEmpty);
    await saveName(tester, 'a' * 50);
    expect(repository.names, hasLength(1));
  });

  testWidgets('FR-AUTH-13 alan hatası alanın altında, diğeri kutuda', (
    tester,
  ) async {
    await open(tester);
    repository.profileError = const ApiException(
      status: 400,
      message: 'Görünen ad geçersiz',
      fieldErrors: {'displayName': 'Görünen ad geçersiz'},
    );
    await saveName(tester, 'Yeni Ad');
    expect(
      find.descendant(
        of: find.byType(AppTextField),
        matching: find.text('Görünen ad geçersiz'),
      ),
      findsOneWidget,
    );
    expect(find.byType(InfoBox), findsNothing);

    repository.profileError = const ApiException(
      status: 500,
      message: 'Sunucuda bir hata oluştu',
    );
    await saveName(tester, 'Yeni Ad');
    expect(
      find.widgetWithText(InfoBox, 'Sunucuda bir hata oluştu'),
      findsOneWidget,
    );
    expect(fieldText(tester), 'Yeni Ad');
  });

  testWidgets('FR-AUTH-13 oturumun gösterdiği hata formda yinelenmez', (
    tester,
  ) async {
    await open(tester);
    repository.profileError = const ApiException(
      status: 403,
      message: 'Bu işlem için yetkiniz yok',
      handledBySession: true,
    );
    await saveName(tester, 'Yeni Ad');
    expect(repository.names, ['Yeni Ad']);
    expect(find.byType(InfoBox), findsNothing);
    expect(save, findsOneWidget);
  });

  testWidgets('FR-AUTH-13 "Kaydet"e iki kez basılınca tek istek gider', (
    tester,
  ) async {
    await open(tester);
    final gate = repository.gate = Completer<void>();
    await tester.enterText(name, 'Yeni Ad');
    await tester.tap(save);
    await tester.tap(save);
    await tester.pump();
    expect(find.text('Kaydediliyor'), findsOneWidget);
    await tester.tap(find.byType(FilledButton), warnIfMissed: false);
    gate.complete();
    await tester.pumpAndSettle();
    expect(repository.names, ['Yeni Ad']);
    expect(save, findsOneWidget);
  });

  testWidgets('FR-MOB-07 ad kaydı sürerken çıkılırsa eski kullanıcı geri '
      'gelmez', (tester) async {
    await open(tester);
    await tester.enterText(name, 'Yeni Ad');
    final gate = repository.gate = Completer<void>();
    await tester.tap(save);
    await tester.pump();
    repository.gate = null;
    await tap(tester, find.text('Çıkış yap'));
    await tap(tester, find.widgetWithText(FilledButton, 'Çıkış yap'));
    expect(find.byType(LoginScreen), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();
    expect(container.read(authProvider), isA<SignedOut>());
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Adın güncellendi'), findsNothing);
  });

  testWidgets('FR-AUTH-15 çıkış onay ister, vazgeçince istek yok', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text('Çıkış yap'));
    expect(find.text('Çıkış yapılsın mı?'), findsOneWidget);
    expect(
      find.text('Yeniden girmek için e-posta ve şifren gerekir.'),
      findsOneWidget,
    );
    await tap(tester, find.text('Vazgeç'));
    expect(repository.logoutCount, 0);
    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  testWidgets('FR-AUTH-15 onaylanınca istek gider ve Login açılır', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text('Çıkış yap'));
    final gate = repository.gate = Completer<void>();
    await tap(tester, find.widgetWithText(FilledButton, 'Çıkış yap'));
    expect(find.text('Çıkış yapılıyor'), findsOneWidget);
    await tester.tap(find.text('Çıkış yapılıyor'), warnIfMissed: false);
    await tester.pump();
    expect(find.byType(AlertDialog), findsNothing);
    gate.complete();
    await tester.pumpAndSettle();
    expect(repository.logoutCount, 1);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('FR-AUTH-14 "Şifre değiştir" ayrı sayfa açar', (tester) async {
    await open(tester);
    await tap(tester, find.text('Şifre değiştir'));
    expect(find.byType(ChangePasswordScreen), findsOneWidget);
  });
}
