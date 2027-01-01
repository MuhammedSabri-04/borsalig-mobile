// P04 – Rol adları, P11 – açıklamalar
/// Kullanıcının tek global rolü. Sadece etiket, açıklama ve istek değeridir:
/// hiçbir karar rol adıyla verilmez, yetki koduna bakılır (M6).
///
/// Sıra, rol seçilen yerlerdeki sıradır.
enum RoleName {
  investor('INVESTOR', 'Yatırımcı', 'Emir verir, lig kurar ve katılır'),
  viewer('VIEWER', 'İzleyici', 'Sadece görür, işlem yapamaz'),
  marketManager(
    'MARKET_MANAGER',
    'Piyasa Yöneticisi',
    'Varlık, piyasa olayı ve duyuru yönetir',
  ),
  admin('ADMIN', 'Admin', 'Her şeyi yönetir, emir vermez');

  const RoleName(this.code, this.label, this.description);

  final String code;
  final String label;

  /// Rolün başlangıçtaki yetkilerini anlatır. Yetkiler sonradan değişirse
  /// metin değişmez.
  final String description;

  static RoleName? fromCode(String code) {
    for (final value in values) {
      if (value.code == code) return value;
    }
    return null;
  }
}
