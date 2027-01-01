// P10 – Ayarlar ekranı
import 'package:borsalig_mobile/core/config/app_config.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/models/app_settings.dart';
import 'package:borsalig_mobile/providers/settings_providers.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/info_row.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tema, fiyat aralığı, geliştirici modu ve uygulama bilgisi (FR-MOB-12, 13).
/// Ayarlar cihazdadır, backend'e gitmez. Seçim hemen uygulanır ve saklanır.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.watch(settingsProvider.notifier);
    return Scaffold(
      appBar: const AppTopBar(title: 'Ayarlar', showBack: true),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ChoiceBlock(
                title: 'Tema',
                options: {
                  for (final theme in ThemeChoice.values) theme: theme.label,
                },
                selected: settings.theme,
                onChanged: notifier.setTheme,
              ),
              const Divider(),
              _ChoiceBlock(
                title: 'Fiyatlar ne sıklıkla yenilensin?',
                options: {
                  for (final seconds in AppSettings.refreshOptions)
                    seconds: '$seconds saniye',
                },
                selected: settings.refreshSeconds,
                onChanged: notifier.setRefreshSeconds,
              ),
              const Divider(),
              // Yayın sürümünde satır hiç yoktur (M11).
              if (kDebugMode) ...[
                _DeveloperSwitch(
                  value: settings.developerMode,
                  onChanged: notifier.setDeveloperMode,
                ),
                const Divider(),
              ],
              const InfoRow(label: 'Sürüm', value: AppConfig.version),
              InfoRow(
                label: 'Sunucu',
                value: AppConfig.serverLabel(AppConfig.apiBaseUrl),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Başlık ve altında yan yana seçenekler, biri her zaman seçilidir.
class _ChoiceBlock<T> extends StatelessWidget {
  const _ChoiceBlock({
    required this.title,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final String title;

  /// Değer → ekrandaki metin.
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleSmall),
          const SizedBox(height: 10),
          SegmentedButton<T>(
            // Seçenekler satırın genişliğini eşit bölüşür.
            expandedInsets: EdgeInsets.zero,
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(
              // Kutu yazıyla birlikte 48 dp olur.
              padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
              textStyle: theme.textTheme.titleSmall,
              foregroundColor: scheme.onSurface,
              selectedBackgroundColor: scheme.primary,
              selectedForegroundColor: scheme.onPrimary,
              side: BorderSide(
                color: AppColors.of(context).choiceLine,
                width: 1.5,
              ),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(4)),
              ),
            ),
            segments: [
              for (final MapEntry(key: value, value: label) in options.entries)
                ButtonSegment(value: value, label: Text(label)),
            ],
            selected: {selected},
            onSelectionChanged: (values) => onChanged(values.single),
          ),
        ],
      ),
    );
  }
}

class _DeveloperSwitch extends StatelessWidget {
  const _DeveloperSwitch({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      title: Text('Geliştirici modu', style: theme.textTheme.titleSmall),
      subtitle: Text(
        'Gizli butonları göster. Sadece test sürümünde görünür.',
        style: theme.textTheme.bodySmall!.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      value: value,
      onChanged: onChanged,
    );
  }
}
