// P03 – Başlangıç
import 'package:borsalig_mobile/app.dart';
import 'package:borsalig_mobile/core/config/app_config.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/services/settings_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final problem = AppConfig.validate(
    AppConfig.apiBaseUrl,
    release: kReleaseMode,
  );
  if (problem != null) {
    runApp(ConfigErrorApp(reason: problem));
    return;
  }

  final settings = await SettingsStorage.create();
  runApp(
    ProviderScope(
      // Riverpod hatayı kendiliğinden yeniden denemesin: hata ekranı hemen
      // görünür, "Tekrar dene" kullanıcının elindedir.
      retry: (_, _) => null,
      overrides: [settingsStorageProvider.overrideWithValue(settings)],
      child: const BorsaLigApp(),
    ),
  );
}
