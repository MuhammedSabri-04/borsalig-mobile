// P11 – Yönetim ekranındaki kullanıcı
import 'package:borsalig_mobile/models/role_name.dart';

/// Yönetilen hesap (API'de `DtoAdminUser`). Oturumdaki kullanıcı `User`'dır:
/// onda yetkiler, bunda hesabın durumu ve kayıt zamanı vardır.
class AdminUser {
  const AdminUser({
    required this.id,
    required this.email,
    required this.displayName,
    required this.roleCode,
    required this.isActive,
    required this.createdAt,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) => AdminUser(
    id: json['id'] as int,
    email: json['email'] as String,
    displayName: json['displayName'] as String,
    roleCode: json['role'] as String,
    isActive: json['active'] as bool,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  final int id;
  final String email;
  final String displayName;
  final String roleCode;
  final bool isActive;

  /// İstanbul saati, dönüştürülmeden gösterilir (M27).
  final DateTime createdAt;

  /// Bilinmeyen bir rol gelirse kodu gösterilir.
  String get roleLabel => RoleName.fromCode(roleCode)?.label ?? roleCode;
}
