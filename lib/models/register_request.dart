// P04 – Kayıt isteği
/// Rol alanı yoktur: kayıt olan herkes Yatırımcı'dır (FR-AUTH-02).
class RegisterRequest {
  const RegisterRequest({
    required this.email,
    required this.password,
    required this.displayName,
  });

  final String email;
  final String password;
  final String displayName;

  Map<String, dynamic> toJson() => {
    'email': email,
    'password': password,
    'displayName': displayName,
  };
}
