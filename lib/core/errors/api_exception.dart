// P03 – API hatası
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.status,
    this.code,
    this.fieldErrors = const {},
    this.handledBySession = false,
  });

  /// HTTP durumu. Cevap hiç gelmediyse (ağ hatası, zaman aşımı) null.
  final int? status;

  /// Backend'in MessageType kodu, ör. "1004".
  final String? code;

  /// Ekranda gösterilecek metin. Alan hatalarında mesajların birleşimi.
  final String message;

  /// 400 cevabındaki alan hataları: alan adı → mesaj.
  final Map<String, String> fieldErrors;

  /// Token'lı istekte 401 veya 403: mesajı oturum katmanı gösterdi,
  /// ekran tekrarlamaz. ApiClient doldurur.
  final bool handledBySession;

  bool get isNetwork => status == null;

  @override
  String toString() => 'ApiException($status, $code, $message)';
}
