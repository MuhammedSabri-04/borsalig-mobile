// P03 – Uygulama ayarları
enum ThemeChoice {
  light('Açık'),
  dark('Koyu'),
  system('Sistem');

  const ThemeChoice(this.label);

  final String label;

  /// Saklanan değer enum adıdır: `light`, `dark`, `system`.
  static ThemeChoice? fromCode(String? code) =>
      values.where((choice) => choice.name == code).firstOrNull;
}

class AppSettings {
  const AppSettings({
    this.theme = ThemeChoice.system,
    this.refreshSeconds = 5,
    this.developerMode = false,
  });

  /// Saklanmamış veya geçersiz değer yerine varsayılan kullanılır.
  factory AppSettings.fromStored({
    String? theme,
    int? refreshSeconds,
    bool? developerMode,
  }) {
    const defaults = AppSettings();
    return AppSettings(
      theme: ThemeChoice.fromCode(theme) ?? defaults.theme,
      refreshSeconds: refreshOptions.contains(refreshSeconds)
          ? refreshSeconds!
          : defaults.refreshSeconds,
      developerMode: developerMode ?? defaults.developerMode,
    );
  }

  static const refreshOptions = [3, 5];

  final ThemeChoice theme;
  final int refreshSeconds;
  final bool developerMode;

  AppSettings copyWith({
    ThemeChoice? theme,
    int? refreshSeconds,
    bool? developerMode,
  }) => AppSettings(
    theme: theme ?? this.theme,
    refreshSeconds: refreshSeconds ?? this.refreshSeconds,
    developerMode: developerMode ?? this.developerMode,
  );
}
