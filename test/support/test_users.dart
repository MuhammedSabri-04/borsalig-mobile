// P04 – Testlerde kullanılan örnek kullanıcılar, P07 – dört rol, P10 – ad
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

const _marketPermissions = {
  Permissions.marketManage,
  Permissions.instrumentCreate,
  Permissions.instrumentUpdate,
  Permissions.instrumentDelete,
  Permissions.marketEventTrigger,
  Permissions.announcementCreate,
  Permissions.announcementUpdate,
  Permissions.announcementDelete,
  Permissions.reportRead,
  Permissions.leagueRead,
};

const marketManager = User(
  id: 14,
  email: 'derya@example.com',
  displayName: 'Derya Su',
  roleCode: 'MARKET_MANAGER',
  permissions: _marketPermissions,
);

const admin = User(
  id: 1,
  email: 'admin@example.com',
  displayName: 'Ada Admin',
  roleCode: 'ADMIN',
  permissions: {
    Permissions.userRead,
    Permissions.userCreate,
    Permissions.userUpdate,
    Permissions.userDelete,
    Permissions.roleManage,
    ..._marketPermissions,
  },
);

User renamed(User user, String displayName) => User(
  id: user.id,
  email: user.email,
  displayName: displayName,
  roleCode: user.roleCode,
  permissions: user.permissions,
);

Map<String, dynamic> userJson(User user) => {
  'id': user.id,
  'email': user.email,
  'displayName': user.displayName,
  'role': user.roleCode,
  'permissions': user.permissions.toList(),
};
