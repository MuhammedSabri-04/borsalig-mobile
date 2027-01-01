// P05 – Piyasa modeli, P10 – kısa saat yazısı

/// Piyasa ve şu anki durumu (API'de `DtoMarket`).
class Market {
  const Market({
    required this.id,
    required this.code,
    required this.name,
    required this.currency,
    required this.openTime,
    required this.closeTime,
    required this.commissionRate,
    required this.weekendOpen,
    required this.active,
    required this.isOpen,
  });

  factory Market.fromJson(Map<String, dynamic> json) => Market(
    id: json['id'] as int,
    code: json['code'] as String,
    name: json['name'] as String,
    currency: json['currency'] as String,
    openTime: json['openTime'] as String,
    closeTime: json['closeTime'] as String,
    commissionRate: (json['commissionRate'] as num).toDouble(),
    weekendOpen: json['weekendOpen'] as bool,
    active: json['active'] as bool,
    isOpen: json['open'] as bool,
  );

  final int id;
  final String code;
  final String name;

  /// Sadece bilgi etiketi, bütün tutarlar sanal TL'dir (S10).
  final String currency;

  /// "10:00:00" biçiminde İstanbul saati.
  final String openTime;
  final String closeTime;

  /// 0,002 = binde 2.
  final double commissionRate;
  final bool weekendOpen;
  final bool active;

  /// Şu an açık mı. Backend hesaplar, mobil saate bakmaz.
  final bool isOpen;

  /// Süzgeçte ve başlıkta görünen durum. Pasif piyasa sadece yetkilisine gelir.
  String get stateLabel => !active
      ? 'Pasif'
      : isOpen
      ? 'Açık'
      : 'Kapalı';

  /// İki saat eşitse piyasa bütün gün açıktır.
  bool get _isAllDay => openTime == closeTime;

  String get _hours => '${_minutes(openTime)}–${_minutes(closeTime)}';

  /// "10:00–18:00, hafta sonu kapalı"
  String get hoursLabel {
    final hours = _isAllDay ? 'Gün boyu açık' : _hours;
    return weekendOpen ? hours : '$hours, hafta sonu kapalı';
  }

  /// Yanında durumu da yazan satırda: "10:00–18:00" veya "Gün boyu".
  String get shortHoursLabel => _isAllDay ? 'Gün boyu' : _hours;

  static String _minutes(String time) =>
      time.length > 5 ? time.substring(0, 5) : time;
}
