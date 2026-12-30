// P04 – Açılış ekranı testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/screens/auth/login_screen.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/pump_session.dart';

const _connecting = 'Sunucuya bağlanılıyor';
const _wakingUp = 'Sunucu uyanıyor, bu 1–2 dakika sürebilir.';

void main() {
  late FakeAuthRepository repository;

  setUp(() => repository = FakeAuthRepository());

  testWidgets('FR-MOB-02 token yoksa istek atılmadan Login açılır', (
    tester,
  ) async {
    await pumpSession(tester, repository);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(repository.meRequests, isEmpty);
  });

  testWidgets('FR-AUTH-12 token varsa Login görünmeden Ana sayfa açılır', (
    tester,
  ) async {
    repository.gate = Completer();
    await pumpSession(tester, repository, savedToken: 'token-1');
    expect(find.text(_connecting), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);

    repository.gate!.complete();
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.byType(LoginScreen), findsNothing);
    }
    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('FR-MOB-03 uyanma metni 10 saniye sonra gelir, sonra kalkar', (
    tester,
  ) async {
    repository.gate = Completer();
    await pumpSession(tester, repository, savedToken: 'token-1');
    await tester.pump(const Duration(milliseconds: 9500));
    expect(find.text(_wakingUp), findsNothing);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(_wakingUp), findsOneWidget);

    repository.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text(_wakingUp), findsNothing);
  });

  testWidgets('FR-MOB-02 sunucuya ulaşılamazsa Tekrar dene oturumu açar', (
    tester,
  ) async {
    repository.error = const ApiException(message: 'Sunucuya ulaşılamadı');
    await pumpSession(tester, repository, savedToken: 'token-1');
    expect(find.text('Sunucuya ulaşılamadı'), findsOneWidget);
    expect(find.text(_connecting), findsNothing);

    repository.error = null;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('FR-MOB-02 hatada Çıkış yap token\'ı siler, Login açar', (
    tester,
  ) async {
    repository.error = const ApiException(
      status: 503,
      message: 'Sunucuda bir hata oluştu',
    );
    await pumpSession(tester, repository, savedToken: 'token-1');
    expect(find.text('Sunucuda bir hata oluştu'), findsOneWidget);

    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(repository.logoutCount, 0);
    expect(await const FlutterSecureStorage().readAll(), isEmpty);
  });

  testWidgets('NFR-MOB-11 çubuklar hareketliyken de açılış tamamlanır', (
    tester,
  ) async {
    repository.gate = Completer();
    await pumpSession(
      tester,
      repository,
      savedToken: 'token-1',
      animations: true,
    );
    final user = find.ancestor(
      of: find.text('Sen'),
      matching: find.byType(AnimatedPositioned),
    );
    final tops = <double>{};
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      tops.add(tester.getRect(user).top);
    }
    expect(tops.length, greaterThan(2), reason: 'kullanıcının çubuğu oynar');

    repository.gate!.complete();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(DashboardScreen), findsOneWidget);
  });
}
