// P04 – Kullanıcı modeli
import 'package:borsalig_mobile/models/role_name.dart';

/// Oturumdaki kullanıcı (API'de `DtoUser`).
class User {
  const User({
    required this.id,
    required this.email,
    required this.displayName,
    required this.roleCode,
    required this.permissions,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as int,
    email: json['email'] as String,
    displayName: json['displayName'] as String,
    roleCode: json['role'] as String,
    permissions: {...(json['permissions'] as List).cast<String>()},
  );

  final int id;
  final String email;
  final String displayName;
  final String roleCode;
  final Set<String> permissions;

  /// Bilinmeyen bir rol gelirse kodu gösterilir.
  String get roleLabel => RoleName.fromCode(roleCode)?.label ?? roleCode;
}
