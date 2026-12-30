// P03 – Ayar provider'ı testleri
import 'package:borsalig_mobile/models/app_settings.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/providers/settings_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_settings_storage.dart';

void main() {
  ProviderContainer containerOf(FakeSettingsStorage storage) =>
      ProviderContainer.test(
        overrides: [settingsStorageProvider.overrideWithValue(storage)],
      );

  test('FR-MOB-12 varsayılanlar: sistem teması, 5 saniye', () {
    final settings = containerOf(FakeSettingsStorage()).read(settingsProvider);
    expect(settings.theme, ThemeChoice.system);
    expect(settings.refreshSeconds, 5);
    expect(settings.developerMode, isFalse);
  });

  test('FR-MOB-12 seçim hemen uygulanır ve saklanır', () async {
    final storage = FakeSettingsStorage();
    final container = containerOf(storage);
    final notifier = container.read(settingsProvider.notifier);
    await notifier.setTheme(ThemeChoice.dark);
    await notifier.setRefreshSeconds(3);

    expect(container.read(settingsProvider).theme, ThemeChoice.dark);
    expect(container.read(refreshSecondsProvider), 3);
    expect(storage.themeMode, 'dark');
    expect(storage.refreshSeconds, 3);
  });

  test('FR-MOB-12 geçersiz kayıt yerine varsayılan kullanılır', () {
    final container = containerOf(
      FakeSettingsStorage(themeMode: 'mor', refreshSeconds: 0),
    );
    expect(container.read(settingsProvider).theme, ThemeChoice.system);
    expect(container.read(refreshSecondsProvider), 5);
  });

  test('FR-MOB-13 geliştirici modu debug derlemede açılır', () async {
    final container = containerOf(FakeSettingsStorage());
    expect(container.read(developerModeProvider), isFalse);
    await container.read(settingsProvider.notifier).setDeveloperMode(true);
    expect(container.read(developerModeProvider), isTrue);
  });
}
