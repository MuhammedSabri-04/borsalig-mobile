// P03 – Ayar saklama
import 'package:shared_preferences/shared_preferences.dart';

/// Cihazda duran ayarlar (M4). Token ve kullanıcı verisi buraya yazılmaz.
class SettingsStorage {
  SettingsStorage._(this._prefs);

  static const _themeMode = 'theme_mode';
  static const _refreshSeconds = 'refresh_seconds';
  static const _developerMode = 'developer_mode';

  final SharedPreferencesWithCache _prefs;

  /// `main` içinde bir kez açılır, sonrasında okumak için beklenmez.
  static Future<SettingsStorage> create() async => SettingsStorage._(
    await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: {_themeMode, _refreshSeconds, _developerMode},
      ),
    ),
  );

  String? get themeMode => _prefs.getString(_themeMode);
  int? get refreshSeconds => _prefs.getInt(_refreshSeconds);
  bool? get developerMode => _prefs.getBool(_developerMode);

  Future<void> setThemeMode(String value) =>
      _prefs.setString(_themeMode, value);
  Future<void> setRefreshSeconds(int value) =>
      _prefs.setInt(_refreshSeconds, value);
  Future<void> setDeveloperMode(bool value) =>
      _prefs.setBool(_developerMode, value);
}
