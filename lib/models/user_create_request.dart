// P11 – Kullanıcı ekleme isteği
/// `POST /admin/users` gövdesi (API'de `DtoUserCreateIU`).
class UserCreateRequest {
  const UserCreateRequest({
    required this.email,
    required this.password,
    required this.displayName,
    required this.roleCode,
  });

  final String email;
  final String password;
  final String displayName;
  final String roleCode;

  Map<String, dynamic> toJson() => {
    'email': email,
    'password': password,
    'displayName': displayName,
    'role': roleCode,
  };
}
