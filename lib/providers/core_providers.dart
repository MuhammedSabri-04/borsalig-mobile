// P03 – Servis provider'ları
import 'package:borsalig_mobile/core/config/app_config.dart';
import 'package:borsalig_mobile/services/api_client.dart';
import 'package:borsalig_mobile/services/settings_storage.dart';
import 'package:borsalig_mobile/services/token_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

/// Açılması beklenen tek servis olduğu için `main` içinde hazır verilir.
final settingsStorageProvider = Provider<SettingsStorage>(
  (ref) => throw StateError('settingsStorageProvider main içinde verilmedi'),
);

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(
    baseUrl: AppConfig.apiBaseUrl,
    tokenStorage: ref.watch(tokenStorageProvider),
  ),
);
