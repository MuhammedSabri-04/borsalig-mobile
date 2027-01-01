// P03 – Uygulama kökü, P04 – mesajlar, P08 – mesajın eylemi, P10 – giriş
// geçişi
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/theme/app_theme.dart';
import 'package:borsalig_mobile/models/app_settings.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/settings_providers.dart';
import 'package:borsalig_mobile/widgets/welcome_transition.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BorsaLigApp extends ConsumerStatefulWidget {
  const BorsaLigApp({super.key});

  @override
  ConsumerState<BorsaLigApp> createState() => _BorsaLigAppState();
}

class _BorsaLigAppState extends ConsumerState<BorsaLigApp> {
  /// Mesaj hangi sayfada olunursa olunsun gösterilsin diye uygulamanın kökünde.
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  void _showMessage(AppMessage? message) {
    if (message == null) return;
    _messenger.currentState
      ?..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message.text),
          action: switch (message.action) {
            final action? => SnackBarAction(
              label: action.label,
              onPressed: action.onPressed,
            ),
            null => null,
          },
          // Eylemi olan mesaj, bu yazılmazsa kendiliğinden kapanmaz.
          persist: false,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(messageProvider, (_, message) => _showMessage(message));
    final theme = ref.watch(settingsProvider.select((s) => s.theme));
    return MaterialApp.router(
      title: 'BorsaLig',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messenger,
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
      // `builder` bütün sayfaların üstündedir: sayfa değişirken örtü kalır.
      builder: (context, child) => WelcomeTransition(child: child!),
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
