// P03 – Uygulama açılış testleri
import 'package:borsalig_mobile/app.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/screens/auth/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_settings_storage.dart';
import 'support/pump_app.dart';

void main() {
  Future<BuildContext> pumpBorsaLig(
    WidgetTester tester, {
    String? themeMode,
  }) async {
    setDevice(tester);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          settingsStorageProvider.overrideWithValue(
            FakeSettingsStorage(themeMode: themeMode),
          ),
        ],
        child: const BorsaLigApp(),
      ),
    );
    await tester.pumpAndSettle();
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
}
