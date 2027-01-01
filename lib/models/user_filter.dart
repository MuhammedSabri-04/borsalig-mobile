// P11 – Kullanıcı listesinin süzgeci

/// Arama metni ve rol. Provider'ın parametresi olduğu için içeriği aynı olan
/// iki süzgeç eşit sayılır.
class UserFilter {
  const UserFilter({this.query = '', this.roleCode});

  final String query;

  /// Null: bütün roller.
  final String? roleCode;

  UserFilter withQuery(String query) =>
      UserFilter(query: query, roleCode: roleCode);

  UserFilter withRole(String? roleCode) =>
      UserFilter(query: query, roleCode: roleCode);

  @override
  bool operator ==(Object other) =>
      other is UserFilter && other.query == query && other.roleCode == roleCode;

  @override
  int get hashCode => Object.hash(query, roleCode);
}
