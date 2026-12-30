// P04 – Rol adları
/// Kullanıcının tek global rolü. Sadece etiket içindir: hiçbir karar rol
/// adıyla verilmez, yetki koduna bakılır (M6).
enum RoleName {
  admin('ADMIN', 'Admin'),
  marketManager('MARKET_MANAGER', 'Piyasa Yöneticisi'),
  investor('INVESTOR', 'Yatırımcı'),
  viewer('VIEWER', 'İzleyici');

  const RoleName(this.code, this.label);

  final String code;
  final String label;

  static RoleName? fromCode(String code) {
    for (final value in values) {
      if (value.code == code) return value;
    }
    return null;
  }
}
