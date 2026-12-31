// P03 – Uygulama açılış testleri, P04 – mesajlar, P08 – mesajın eylemi
import 'dart:async';

import 'package:borsalig_mobile/app.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/screens/auth/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth_repository.dart';
import 'support/fake_settings_storage.dart';
import 'support/pump_session.dart';

void main() {
  /// Uygulamayı sunucu henüz cevap vermemişken, yani açılış ekranında bırakır.
  Future<BuildContext> pumpBorsaLig(
    WidgetTester tester, {
    String? themeMode,
  }) async {
    await pumpSession(
      tester,
      FakeAuthRepository()..gate = Completer(),
      savedToken: 'token-1',
      settings: FakeSettingsStorage(themeMode: themeMode),
    );
    return tester.element(find.byType(SplashScreen));
  }

  testWidgets('NFR-MOB-07 uygulama açılış ekranıyla başlar', (tester) async {
    await pumpBorsaLig(tester);
    expect(find.text('BorsaLig'), findsOneWidget);
    expect(
      find.text('Sanal parayla al sat, arkadaşlarını geç.'),
      findsOneWidget,
    );
  });

  testWidgets('FR-MOB-12 kayıtlı koyu tema açılışta uygulanır', (tester) async {
    final context = await pumpBorsaLig(tester, themeMode: 'dark');
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(AppColors.of(context), AppColors.dark);
  });

  testWidgets('FR-MOB-12 sistem teması cihazın temasını izler', (tester) async {
    final context = await pumpBorsaLig(tester);
    expect(Theme.of(context).brightness, Brightness.light);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets('NFR-MOB-06 Flutter\'ın kendi metinleri Türkçedir', (
    tester,
  ) async {
    final context = await pumpBorsaLig(tester);
    expect(MaterialLocalizations.of(context).copyButtonLabel, 'Kopyala');
  });

  testWidgets('NFR-MOB-05 adres yoksa nedeni ve çözümü yazılır', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ConfigErrorApp(reason: 'API adresi verilmedi'),
    );
    expect(find.text('API adresi verilmedi'), findsOneWidget);
    expect(find.textContaining('--dart-define=API_BASE_URL'), findsOneWidget);
  });

  testWidgets('FR-MOB-05 yeni mesaj eskisinin yerine geçer', (tester) async {
    final container = await pumpSession(tester, FakeAuthRepository());
    final messages = container.read(messageProvider.notifier);
    for (final text in ['Birinci', 'Birinci', 'İkinci']) {
      messages.show(text);
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text(text), findsOneWidget);
    }
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('FR-WCH-06 eylemli mesajda buton çalışır ve mesajı kapatır', (
    tester,
  ) async {
    final container = await pumpSession(tester, FakeAuthRepository());
    var undone = 0;
    container
        .read(messageProvider.notifier)
        .show('Çıkarıldı', action: MessageAction('Geri al', () => undone++));
    await tester.pumpAndSettle();
    expect(find.text('Çıkarıldı'), findsOneWidget);
    await tester.tap(find.text('Geri al'));
    await tester.pumpAndSettle();
    expect(undone, 1);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('FR-WCH-06 eylemli mesaj basılmazsa kendiliğinden kapanır', (
    tester,
  ) async {
    final container = await pumpSession(tester, FakeAuthRepository());
    var undone = 0;
    container
        .read(messageProvider.notifier)
        .show('Çıkarıldı', action: MessageAction('Geri al', () => undone++));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Geri al'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
    expect(undone, 0);
  });
}
