// P04 – Ekranların ölçü ve kontrast testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/core/theme/app_theme.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_settings_storage.dart';
import '../support/pump_app.dart';
import '../support/pump_session.dart';
import '../support/test_users.dart';

/// Ekranı açmak için uygulama açıldıktan sonra yapılacaklar.
typedef _Steps = Future<void> Function(WidgetTester tester);

typedef _Case = ({
  FakeAuthRepository Function() repository,
  bool signedIn,
  _Steps? steps,
  String text,
});

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Menü, dar ekranda altta etiketiyle, geniş ekranda yanda simgesiyledir.
Future<void> _openMenu(WidgetTester tester) =>
    _tap(tester, find.byIcon(Icons.menu));

const _longWait = 'Açılış, uzun bekleme';

const _error = ApiException(
  message: 'Sunucuya ulaşılamadı, internet bağlantını kontrol et',
);

final _cases = <String, _Case>{
  'Açılış': (
    repository: () => FakeAuthRepository()..gate = Completer(),
    signedIn: true,
    steps: null,
    text: 'Sunucuya bağlanılıyor',
  ),
  _longWait: (
    repository: () => FakeAuthRepository()..gate = Completer(),
    signedIn: true,
    steps: (tester) => tester.pump(const Duration(seconds: 11)),
    text: 'Sunucu uyanıyor, bu 1–2 dakika sürebilir.',
  ),
  'Açılış hatası': (
    repository: () => FakeAuthRepository()..error = _error,
    signedIn: true,
    steps: null,
    text: 'Tekrar dene',
  ),
  'Giriş': (
    repository: FakeAuthRepository.new,
    signedIn: false,
    steps: null,
    text: 'Hesabın yok mu?',
  ),
  'Giriş hatası': (
    repository: () => FakeAuthRepository()..error = _error,
    signedIn: false,
    steps: (tester) async {
      await tester.enterText(find.byType(TextFormField).first, 'e@example.com');
      await tester.enterText(find.byType(TextFormField).last, 'ornek-sifre');
      await _tap(tester, find.widgetWithText(FilledButton, 'Giriş yap'));
    },
    text: _error.message,
  ),
  'Kayıt': (
    repository: FakeAuthRepository.new,
    signedIn: false,
    steps: (tester) => _tap(tester, find.text('Kayıt ol')),
    text: 'Zaten hesabın var mı?',
  ),
  'Kayıt hatası': (
    repository: FakeAuthRepository.new,
    signedIn: false,
    steps: (tester) async {
      await _tap(tester, find.text('Kayıt ol'));
      await _tap(tester, find.widgetWithText(FilledButton, 'Kayıt ol'));
    },
    text: 'Görünen ad boş olamaz',
  ),
  'Ana sayfa': (
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: null,
    text: 'Merhaba, Elif Demir',
  ),
  'Çıkış diyaloğu': (
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: (tester) => _tap(tester, find.text('Çıkış yap')),
    text: 'Çıkış yapılsın mı?',
  ),
  'Menü': (
    repository: FakeAuthRepository.new,
    signedIn: true,
    steps: _openMenu,
    text: 'Menü henüz boş',
  ),
};

void main() {
  test('NFR-MOB-11 petrol zemindeki ikincil yazı iki temada okunur', () {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      final colors = theme.extension<AppColors>()!;
      final contrast =
          (colors.onBandSoft.computeLuminance() + 0.05) /
          (colors.band.computeLuminance() + 0.05);
      expect(contrast, greaterThanOrEqualTo(4.5));
    }
  });

  Future<void> open(
    WidgetTester tester,
    _Case screen, {
    Size size = normalPhone,
    double textScale = 1,
    bool dark = false,
  }) async {
    await pumpSession(
      tester,
      screen.repository(),
      savedToken: screen.signedIn ? 'token-1' : null,
      size: size,
      textScale: textScale,
      settings: FakeSettingsStorage(themeMode: dark ? 'dark' : 'light'),
    );
    await screen.steps?.call(tester);
    await tester.pumpAndSettle();
    expect(find.text(screen.text), findsOneWidget);
  }

  testWidgets('NFR-MOB-01 klavye açıkken formların butonuna ulaşılır', (
    tester,
  ) async {
    for (final (name, button) in [
      ('Giriş hatası', 'Giriş yap'),
      ('Kayıt hatası', 'Kayıt ol'),
    ]) {
      await open(tester, _cases[name]!, size: smallPhone, textScale: 1.3);
      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      await tester.pumpAndSettle();
      final submit = find.widgetWithText(FilledButton, button);
      await tester.ensureVisible(submit);
      await tester.pumpAndSettle();
      expect(submit.hitTestable(), findsOneWidget, reason: name);
      expect(tester.getRect(submit).bottom, lessThanOrEqualTo(640 - 280));
      expect(tester.takeException(), isNull, reason: name);
      tester.view.resetViewInsets();
    }
  });

  testWidgets('NFR-MOB-01 en uzun ad taşmaz', (tester) async {
    final name = 'Abdurrahman Müşerref ' * 2 + 'Yıldırım';
    expect(name.length, 50);
    final user = User(
      id: investor.id,
      email: investor.email,
      displayName: name,
      roleCode: investor.roleCode,
      permissions: investor.permissions,
    );
    await pumpSession(
      tester,
      FakeAuthRepository(user: user),
      savedToken: 'token-1',
      size: smallPhone,
      textScale: 1.3,
    );
    expect(find.text('Merhaba, $name'), findsOneWidget);
    await _openMenu(tester);
    expect(find.text('$name · Yatırımcı'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final MapEntry(key: name, value: screen) in _cases.entries) {
    testWidgets('NFR-MOB-01 $name küçük, büyük yazılı ve yatay ekrana sığar', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      for (final (size, scale) in [
        (smallPhone, 1.0),
        (smallPhone, 1.3),
        (normalPhone, 1.0),
        (landscapePhone, 1.0),
      ]) {
        await open(tester, screen, size: size, textScale: scale);
        expect(tester.takeException(), isNull, reason: '$size x$scale');
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      }
      semantics.dispose();
    });

    // Hazır denetim ince yazıda harfin yumuşatılmış kenarını yazı rengi
    // sanabiliyor. Bu ekranın yazı rengi aşağıda doğrudan hesaplanır.
    if (name == _longWait) continue;

    for (final dark in [false, true]) {
      final theme = dark ? 'koyu' : 'açık';
      testWidgets('NFR-MOB-11 $name $theme temada okunur ve dokunulur', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await open(tester, screen, dark: dark);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        semantics.dispose();
      });
    }
  }
}
