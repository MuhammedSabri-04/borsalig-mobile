// P11 – Kullanıcı ekle ekranı testleri
import 'dart:async';

import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/role_name.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/screens/users/user_form_screen.dart';
import 'package:borsalig_mobile/screens/users/user_row.dart';
import 'package:borsalig_mobile/screens/users/users_screen.dart';
import 'package:borsalig_mobile/widgets/app_text_field.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/notification_bell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/fake_user_repository.dart';
import '../../support/pump_app.dart';
import '../../support/pump_session.dart';
import '../../support/test_users.dart';

const _password = ' ornek sifre ';

void main() {
  late FakeBackend backend;
  late FakeUserRepository repository;

  setUp(() {
    backend = FakeBackend();
    repository = backend.users
      ..users = [for (var id = 25; id > 0; id--) adminUser(id)];
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, {Size size = normalPhone}) async {
    final container = await pumpSession(
      tester,
      FakeAuthRepository(user: admin),
      savedToken: 'token-1',
      size: size,
      overrides: backend.overrides,
    );
    unawaited(container.read(routerProvider).push(Routes.users));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Kullanıcı ekle'));
    expect(find.byType(UserFormScreen), findsOneWidget);
  }

  Finder field(String label) => find.descendant(
    of: find.byWidgetPredicate(
      (widget) => widget is AppTextField && widget.label == label,
    ),
    matching: find.byType(TextFormField),
  );
  Finder inField(String label, String text) => find.descendant(
    of: find.ancestor(of: field(label), matching: find.byType(AppTextField)),
    matching: find.text(text),
  );
  Finder option(RoleName role) =>
      find.widgetWithText(RadioListTile<RoleName>, role.label);
  final submit = find.widgetWithText(FilledButton, 'Kullanıcıyı ekle');

  Future<void> fill(
    WidgetTester tester, {
    String name = '  Onur Çelik ',
    String email = ' onur@example.com ',
    String password = _password,
  }) async {
    await tester.enterText(field('Görünen ad'), name);
    await tester.enterText(field('E-posta'), email);
    await tester.enterText(field('Şifre'), password);
  }

  /// Form yazılanlarla duruyor.
  void expectFilled() {
    for (final text in ['  Onur Çelik ', ' onur@example.com ', _password]) {
      expect(find.text(text), findsOneWidget);
    }
  }

  testWidgets('FR-USR-03 kurala uymayan alanla istek gitmez', (tester) async {
    await open(tester);
    expect(find.byType(NotificationBell), findsNothing);
    await tap(tester, submit);
    expect(inField('Görünen ad', 'Görünen ad boş olamaz'), findsOneWidget);
    expect(inField('E-posta', 'E-posta boş olamaz'), findsOneWidget);
    expect(inField('Şifre', 'Şifre en az 8 karakter olmalı'), findsOneWidget);

    await fill(tester, name: 'a' * 51, email: 'onur', password: 'ş' * 37);
    await tap(tester, submit);
    expect(
      find.text('Görünen ad en fazla 50 karakter olabilir'),
      findsOneWidget,
    );
    expect(find.text('Geçerli bir e-posta yaz'), findsOneWidget);
    expect(find.text('Şifre çok uzun (en fazla 72 bayt)'), findsOneWidget);
    expect(repository.created, isEmpty);
  });

  testWidgets('FR-USR-03 açılışta Yatırımcı seçilidir, dört rol '
      'açıklamasıyladır', (tester) async {
    await open(tester);
    for (final role in RoleName.values) {
      expect(find.text(role.label), findsOneWidget);
      expect(find.text(role.description), findsOneWidget);
    }
    await fill(tester);
    await tap(tester, submit);
    expect(repository.created.single.roleCode, 'INVESTOR');
  });

  testWidgets('FR-USR-03 seçilen rol gönderilir, listeye dönülür ve yeni '
      'hesap en üsttedir', (tester) async {
    await open(tester);
    await fill(tester);
    await tap(tester, option(RoleName.viewer));
    await tap(tester, submit);
    final request = repository.created.single;
    expect(request.toJson(), {
      'displayName': 'Onur Çelik',
      'email': 'onur@example.com',
      'password': _password,
      'role': 'VIEWER',
    });
    expect(find.byType(UsersScreen), findsOneWidget);
    expect(find.text('Kullanıcı oluşturuldu'), findsOneWidget);
    final first = tester.widget<UserRow>(find.byType(UserRow).first).user;
    expect((first.displayName, first.roleLabel), ('Onur Çelik', 'İzleyici'));
    expect(repository.listRequests.last.page, 0);
    expect(find.textContaining(_password.trim()), findsNothing);
  });

  testWidgets('FR-USR-03 iki kez basınca tek istek gider, beklerken form '
      'kilitlidir', (tester) async {
    await open(tester);
    await fill(tester);
    final gate = repository.gate = Completer<void>();
    await tester.tap(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Kullanıcı ekleniyor'), findsOneWidget);
    await tap(tester, option(RoleName.admin));
    expect(
      tester
          .widget<RadioGroup<RoleName>>(find.byType(RadioGroup<RoleName>))
          .groupValue,
      RoleName.investor,
    );
    expect(tester.widget<TextFormField>(field('E-posta')).enabled, isFalse);
    repository.gate = null;
    gate.complete();
    await tester.pumpAndSettle();
    expect(repository.created, hasLength(1));
    expect(find.byType(UsersScreen), findsOneWidget);
  });

  testWidgets('FR-USR-03 kayıtlı e-posta mesajı alanın altındadır, form dolu '
      'kalır', (tester) async {
    await open(tester);
    await fill(tester);
    await tap(tester, option(RoleName.viewer));
    repository.writeError = const ApiException(
      status: 409,
      code: '1003',
      message: 'Bu e-posta kayıtlı',
    );
    await tap(tester, submit);
    expect(inField('E-posta', 'Bu e-posta kayıtlı'), findsOneWidget);
    expect(find.byType(InfoBox), findsNothing);
    expectFilled();

    // Düzeltip yeniden gönderince eski mesaj kalkar, seçilen rol durur.
    repository.writeError = null;
    await tester.enterText(field('E-posta'), 'onur2@example.com');
    await tap(tester, submit);
    expect(repository.created, hasLength(2));
    expect(repository.created.last.roleCode, 'VIEWER');
    expect(find.byType(UsersScreen), findsOneWidget);
  });

  testWidgets(
    'FR-USR-03 backend\'in alan hataları kendi alanındadır, diğerleri '
    'kutudadır',
    (tester) async {
      await open(tester);
      await fill(tester);
      repository.writeError = const ApiException(
        status: 400,
        code: '1001',
        message: 'Geçersiz istek',
        fieldErrors: {'password': 'Şifre kabul edilmedi'},
      );
      await tap(tester, submit);
      expect(inField('Şifre', 'Şifre kabul edilmedi'), findsOneWidget);
      expect(find.byType(InfoBox), findsNothing);

      repository.writeError = const ApiException(
        status: 404,
        code: '1002',
        message: 'Rol bulunamadı',
      );
      await tap(tester, submit);
      expect(find.widgetWithText(InfoBox, 'Rol bulunamadı'), findsOneWidget);
      expect(find.text('Şifre kabul edilmedi'), findsNothing);
      expectFilled();
    },
  );

  testWidgets('FR-USR-03 cevap gelmezse istek yinelenmez, form dolu kalır, '
      'liste yenilenir', (tester) async {
    await open(tester);
    await fill(tester);
    repository.writeError = const ApiException(message: 'Sunucuya ulaşılamadı');
    await tap(tester, submit);
    expect(
      find.widgetWithText(
        InfoBox,
        'Sunucudan cevap gelmedi. İşlem yapılmış olabilir.',
      ),
      findsOneWidget,
    );
    expectFilled();
    expect(repository.created, hasLength(1));
    expect(repository.listRequests, hasLength(2));
  });

  testWidgets('FR-USR-03 hatalı alan ekranın dışındaysa forma kaydırılır', (
    tester,
  ) async {
    await open(tester, size: smallPhone);
    await tester.ensureVisible(option(RoleName.admin));
    await tester.pumpAndSettle();
    expect(field('Görünen ad').hitTestable(), findsNothing);
    await tap(tester, submit);
    expect(field('Görünen ad').hitTestable(), findsOneWidget);
  });

  testWidgets('FR-USR-03 şifre gizlidir, telefon doldurma önermez', (
    tester,
  ) async {
    await open(tester);
    final inputs = tester.widgetList<EditableText>(find.byType(EditableText));
    expect(
      [for (final input in inputs) input.obscureText],
      [false, false, true],
    );
    for (final input in inputs) {
      expect(input.autofillHints, isNull);
    }
    await tap(tester, find.byTooltip('Şifreyi göster'));
    expect(
      tester.widget<EditableText>(find.byType(EditableText).last).obscureText,
      isFalse,
    );
  });

  testWidgets('FR-USR-08 sayfa USER_CREATE ister', (tester) async {
    final container = await pumpSession(
      tester,
      FakeAuthRepository(
        user: const User(
          id: 40,
          email: 'okuyan@example.com',
          displayName: 'Okuyan',
          roleCode: 'DENEME',
          permissions: {Permissions.userRead},
        ),
      ),
      savedToken: 'token-1',
      overrides: backend.overrides,
    );
    container.read(routerProvider).go(Routes.newUser);
    await tester.pumpAndSettle();
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text('Bu sayfaya erişim yetkin yok'), findsOneWidget);
  });
}
