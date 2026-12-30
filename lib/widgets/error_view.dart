// P03 – Hata görünümü
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:flutter/material.dart';

/// Veri okunamadığında ekranın yerini alır (NFR-MOB-02).
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (title, description) = _texts(error);
    // Küçük ekranda ve büyük yazıda sığmazsa kayar.
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.error_outline, size: 40, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium,
              ),
            ),
            if (description != null) ...[
              const SizedBox(height: 8),
              Text(
                description,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(onPressed: onRetry, child: const Text('Tekrar dene')),
          ],
        ),
      ),
    );
  }

  /// Başlık ve açıklama. Backend mesajı varsa olduğu gibi gösterilir (M34).
  static (String, String?) _texts(Object error) => switch (error) {
    ApiException(isNetwork: true) => (
      'Sunucuya ulaşılamadı',
      'İnternet bağlantını kontrol et. '
          'Sunucu uyuyorsa açılması 1–2 dakika sürebilir.',
    ),
    ApiException(status: 404, :final message) => (
      'Kayıt bulunamadı',
      message == 'Kayıt bulunamadı' ? null : message,
    ),
    ApiException(status: final int status) when status >= 500 => (
      'Sunucuda bir hata oluştu',
      'Biraz sonra yeniden dene.',
    ),
    ApiException(:final message) => (message, null),
    _ => ('Beklenmeyen bir hata oluştu', null),
  };
}
