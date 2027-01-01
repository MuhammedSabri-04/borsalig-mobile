// P12 – Yetki kodu ve açıklaması
/// API'de `DtoPermission`. Açıklama backend'den gelir, mobilde yazılı değildir.
class PermissionInfo {
  const PermissionInfo({required this.code, required this.description});

  factory PermissionInfo.fromJson(Map<String, dynamic> json) => PermissionInfo(
    code: json['code'] as String,
    description: json['description'] as String,
  );

  final String code;
  final String description;
}
