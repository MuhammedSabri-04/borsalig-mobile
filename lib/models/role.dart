// P12 – Rol ve yetki listesi
import 'package:borsalig_mobile/models/role_name.dart';

/// Rolün güncel yetkileri (API'de `DtoRole`). `RoleName` sabit adları tutar,
/// bu ise backend'deki değişebilen listeyi.
class Role {
  const Role({required this.id, required this.code, required this.permissions});

  factory Role.fromJson(Map<String, dynamic> json) => Role(
    id: json['id'] as int,
    code: json['name'] as String,
    permissions: {...(json['permissions'] as List).cast<String>()},
  );

  final int id;
  final String code;
  final Set<String> permissions;

  /// Bilinmeyen bir rol gelirse kodu gösterilir.
  String get label => RoleName.fromCode(code)?.label ?? code;
}
