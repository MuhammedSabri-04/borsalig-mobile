// P04 – Ana sayfa testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/screens/auth/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/pump_session.dart';

void main() {
  late FakeAuthRepository repository;

  Future<void> openDialog(WidgetTester tester) async {
    repository = FakeAuthRepository();
    await pumpSession(tester, repository, savedToken: 'token-1');
    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();
    expect(find.text('Çıkış yapılsın mı?'), findsOneWidget);
  }

  Finder confirm() => find.widgetWithText(FilledButton, 'Çıkış yap');

  testWidgets('FR-AUTH-12 kullanıcının adı ve rolü görünür', (tester) async {
    await pumpSession(tester, FakeAuthRepository(), savedToken: 'token-1');
    expect(find.text('Merhaba, Elif Demir'), findsOneWidget);
    expect(find.text('Yatırımcı'), findsOneWidget);
  });

  testWidgets('FR-AUTH-15 vazgeçince çıkış yapılmaz', (tester) async {
    await openDialog(tester);
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(repository.logoutCount, 0);
    expect(find.text('Merhaba, Elif Demir'), findsOneWidget);
  });

  testWidgets('FR-AUTH-15 onaylayınca beklenir ve Login açılır', (
    tester,
  ) async {
    await openDialog(tester);
    repository
      ..gate = Completer()
      ..error = const ApiException(message: 'Sunucuya ulaşılamadı');
    await tester.tap(confirm());
    await tester.pumpAndSettle();
    expect(find.text('Çıkış yapılıyor'), findsOneWidget);
    await tester.tap(find.text('Çıkış yapılıyor'));
    await tester.pumpAndSettle();
    expect(find.text('Çıkış yapılsın mı?'), findsNothing);

    repository.gate!.complete();
    await tester.pumpAndSettle();
    expect(repository.logoutCount, 1);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });
}
