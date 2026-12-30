// P03 – Uygulama yapılandırması
/// Derlerken `--dart-define` ile verilen değerler.
abstract final class AppConfig {
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Adres kullanılabilirse null, değilse kullanıcıya gösterilecek neden.
  ///
  /// Dart'ın ağ kütüphanesi Android'in düz HTTP yasağına bakmaz. Yayın
  /// sürümünde HTTPS'i bu yüzden burada zorunlu tutarız (NFR-MOB-05).
  static String? validate(String url, {required bool release}) {
    if (url.isEmpty) return 'API adresi verilmedi';
    final uri = Uri.tryParse(url);
    final isHttp = uri != null && {'http', 'https'}.contains(uri.scheme);
    if (!isHttp || uri.host.isEmpty) return 'API adresi geçersiz';
    if (release && uri.scheme != 'https') {
      return 'Yayın sürümünde API adresi HTTPS olmalı';
    }
    return null;
  }
}
