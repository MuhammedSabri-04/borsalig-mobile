// P09 – Bildirim modeli

enum NotificationType {
  priceAlert('PRICE_ALERT', 'Fiyat alarmı'),
  leagueFinished('LEAGUE_FINISHED', 'Lig bitti'),
  orderFilled('ORDER_FILLED', 'Emir gerçekleşti'),
  orderRejected('ORDER_REJECTED', 'Emir reddedildi');

  const NotificationType(this.code, this.label);

  final String code;
  final String label;

  static NotificationType? fromCode(String? code) {
    for (final value in values) {
      if (value.code == code) return value;
    }
    return null;
  }
}

/// Uygulama içi bildirim (API'de `DtoNotification`). Flutter'ın kendi
/// `Notification` sınıfıyla karışmasın diye adı farklıdır.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.typeCode,
    required this.title,
    required this.body,
    required this.isRead,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id'] as int,
        typeCode: json['type'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
        isRead: json['read'] as bool,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  final int id;
  final String typeCode;

  /// Başlık ve metin backend'den hazır gelir, değiştirilmez (M34).
  final String title;
  final String body;
  final bool isRead;
  final DateTime createdAt;

  /// Backend'e sonradan eklenen bir türse null.
  NotificationType? get type => NotificationType.fromCode(typeCode);

  /// Bilinmeyen tür gelirse kodu yazılır.
  String get typeLabel => type?.label ?? typeCode;
}
