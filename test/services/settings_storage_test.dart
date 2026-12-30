// P03 – Ayar saklama testleri
// Sahte depo, shared_preferences'ın kendi platform paketindedir; sadece test
// kullandığı için pubspec.yaml'a ayrıca yazılmaz.
// ignore_for_file: depend_on_referenced_packages
import 'package:borsalig_mobile/services/settings_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('FR-MOB-12 ilk açılışta kayıtlı ayar yoktur', () async {
    final storage = await SettingsStorage.create();
    expect(storage.themeMode, isNull);
    expect(storage.refreshSeconds, isNull);
    expect(storage.developerMode, isNull);
  });

  test('FR-MOB-12 ayarlar uygulama yeniden açılınca korunur', () async {
    final first = await SettingsStorage.create();
    await first.setThemeMode('dark');
    await first.setRefreshSeconds(3);
    await first.setDeveloperMode(true);

    final reopened = await SettingsStorage.create();
    expect(reopened.themeMode, 'dark');
    expect(reopened.refreshSeconds, 3);
    expect(reopened.developerMode, isTrue);
  });
}
