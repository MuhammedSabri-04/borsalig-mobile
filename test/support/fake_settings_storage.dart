// P03 – Testler için sahte ayar deposu
import 'package:borsalig_mobile/services/settings_storage.dart';

class FakeSettingsStorage implements SettingsStorage {
  FakeSettingsStorage({
    this.themeMode,
    this.refreshSeconds,
    this.developerMode,
  });

  @override
  String? themeMode;
  @override
  int? refreshSeconds;
  @override
  bool? developerMode;

  @override
  Future<void> setThemeMode(String value) async => themeMode = value;
  @override
  Future<void> setRefreshSeconds(int value) async => refreshSeconds = value;
  @override
  Future<void> setDeveloperMode(bool value) async => developerMode = value;
}
