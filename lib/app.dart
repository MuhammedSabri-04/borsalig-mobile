// P03 – Uygulama kökü
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/theme/app_theme.dart';
import 'package:borsalig_mobile/models/app_settings.dart';
import 'package:borsalig_mobile/providers/settings_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BorsaLigApp extends ConsumerWidget {
  const BorsaLigApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(settingsProvider.select((s) => s.theme));
    return MaterialApp.router(
      title: 'BorsaLig',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: switch (theme) {
        ThemeChoice.light => ThemeMode.light,
        ThemeChoice.dark => ThemeMode.dark,
        ThemeChoice.system => ThemeMode.system,
      },
      // Flutter'ın kendi metinleri (kopyala menüsü, tarih seçici) Türkçe (M39).
      locale: const Locale('tr'),
      supportedLocales: const [Locale('tr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: ref.watch(routerProvider),
    );
  }
}

/// API adresi kullanılamıyorsa uygulamanın yerine açılır.
class ConfigErrorApp extends StatelessWidget {
  const ConfigErrorApp({super.key, required this.reason});

  final String reason;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'BorsaLig',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: Builder(
      builder: (context) {
        final text = Theme.of(context).textTheme;
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      reason,
                      textAlign: TextAlign.center,
                      style: text.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Uygulamayı şu seçenekle başlat:\n'
                      '--dart-define=API_BASE_URL=<adres>',
                      textAlign: TextAlign.center,
                      style: text.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
