// P03 – Ayar provider'ları
import 'package:borsalig_mobile/models/app_settings.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final storage = ref.watch(settingsStorageProvider);
    return AppSettings.fromStored(
      theme: storage.themeMode,
      refreshSeconds: storage.refreshSeconds,
      developerMode: storage.developerMode,
    );
  }

  Future<void> setTheme(ThemeChoice theme) {
    state = state.copyWith(theme: theme);
    return ref.read(settingsStorageProvider).setThemeMode(theme.name);
  }

  Future<void> setRefreshSeconds(int seconds) {
    state = state.copyWith(refreshSeconds: seconds);
    return ref.read(settingsStorageProvider).setRefreshSeconds(seconds);
  }

  Future<void> setDeveloperMode(bool enabled) {
    state = state.copyWith(developerMode: enabled);
    return ref.read(settingsStorageProvider).setDeveloperMode(enabled);
  }
}

/// `select` sayesinde sadece bu alan değişince dinleyenler yenilenir.
final refreshSecondsProvider = Provider<int>(
  (ref) => ref.watch(settingsProvider.select((s) => s.refreshSeconds)),
);

/// Yayın sürümünde kayıtlı değer ne olursa olsun kapalıdır (M11).
final developerModeProvider = Provider<bool>(
  (ref) =>
      kDebugMode && ref.watch(settingsProvider.select((s) => s.developerMode)),
);
