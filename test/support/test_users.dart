// P04 – Testlerde kullanılan örnek kullanıcılar
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/models/user.dart';

const investor = User(
  id: 12,
  email: 'elif@example.com',
  displayName: 'Elif Demir',
  roleCode: 'INVESTOR',
  permissions: {
    Permissions.alertManage,
    Permissions.leagueCreate,
    Permissions.leagueJoin,
    Permissions.leagueRead,
    Permissions.orderCancel,
    Permissions.orderCreate,
    Permissions.portfolioRead,
    Permissions.watchlistManage,
  },
);

const viewer = User(
  id: 13,
  email: 'can@example.com',
  displayName: 'Can Kaya',
  roleCode: 'VIEWER',
  permissions: {Permissions.leagueRead},
);

Map<String, dynamic> userJson(User user) => {
  'id': user.id,
  'email': user.email,
  'displayName': user.displayName,
  'role': user.roleCode,
  'permissions': user.permissions.toList(),
};
