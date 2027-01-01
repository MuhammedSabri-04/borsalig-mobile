// P11 – Testler için sahte kullanıcı yönetimi repository'si
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/admin_user.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/models/role_name.dart';
import 'package:borsalig_mobile/models/user_create_request.dart';
import 'package:borsalig_mobile/models/user_filter.dart';
import 'package:borsalig_mobile/repositories/user_repository.dart';

const userNotFound = ApiException(
  status: 404,
  code: '1002',
  message: 'Kullanıcı bulunamadı',
);

AdminUser adminUser(
  int id, {
  String? name,
  String? email,
  String role = 'INVESTOR',
  bool isActive = true,
  DateTime? createdAt,
}) => AdminUser(
  id: id,
  email: email ?? 'kullanici$id@example.com',
  displayName: name ?? 'Kullanıcı $id',
  roleCode: role,
  isActive: isActive,
  createdAt: createdAt ?? DateTime(2026, 12, 15, 13, 22),
);

/// Gelen istekleri kaydeder, yazma işlemlerini sahte kullanıcılara uygular.
/// [error] doluysa hata verir, [gate] doluysa test onu tamamlayana kadar
/// cevap vermez.
class FakeUserRepository implements IUserRepository {
  FakeUserRepository({List<AdminUser>? users}) : users = users ?? [];

  /// Yeniden eskiye.
  List<AdminUser> users;
  ApiException? error;

  /// Sadece yazma işlemlerinin hatası.
  ApiException? writeError;
  Completer<void>? gate;

  /// Sadece yazma işlemlerini bekletir.
  Completer<void>? writeGate;

  final listRequests = <({UserFilter filter, int page, int size})>[];
  final detailIds = <int>[];
  final created = <UserCreateRequest>[];
  final roleChanges = <(int, RoleName)>[];
  final activeChanges = <(int, bool)>[];
  final deletedIds = <int>[];

  Future<T> _answer<T>(
    T Function() value, [
    ApiException? ownError,
    Completer<void>? ownGate,
  ]) async {
    // Cevap istek anında belirlenir: test sonradan değiştirirse eski cevap gelir.
    final failure = ownError ?? error;
    final answer = failure == null ? value() : null;
    await (ownGate ?? gate)?.future;
    if (failure != null) throw failure;
    return answer as T;
  }

  Future<T> _write<T>(T Function() value, [ApiException? missing]) =>
      _answer(value, writeError ?? missing, writeGate);

  ApiException? _missing(int id) =>
      users.any((user) => user.id == id) ? null : userNotFound;

  AdminUser _change(int id, {String? role, bool? isActive}) {
    users = [
      for (final user in users)
        user.id == id
            ? adminUser(
                id,
                name: user.displayName,
                email: user.email,
                role: role ?? user.roleCode,
                isActive: isActive ?? user.isActive,
                createdAt: user.createdAt,
              )
            : user,
    ];
    return users.firstWhere((user) => user.id == id);
  }

  @override
  Future<PageResult<AdminUser>> getUsers(
    UserFilter filter, {
    required int page,
    required int size,
  }) {
    listRequests.add((filter: filter, page: page, size: size));
    return _answer(() {
      final query = filter.query.toLowerCase();
      final found = [
        for (final user in users)
          if ((filter.roleCode == null || user.roleCode == filter.roleCode) &&
              '${user.displayName} ${user.email}'.toLowerCase().contains(query))
            user,
      ];
      return PageResult(
        content: found.skip(page * size).take(size).toList(),
        page: page,
        totalPages: (found.length / size).ceil(),
      );
    });
  }

  @override
  Future<AdminUser> getUser(int id) {
    detailIds.add(id);
    return _answer(
      () => users.firstWhere((user) => user.id == id),
      error ?? _missing(id),
    );
  }

  @override
  Future<AdminUser> createUser(UserCreateRequest request) {
    created.add(request);
    return _write(() {
      final user = adminUser(
        500 + created.length,
        name: request.displayName,
        email: request.email,
        role: request.roleCode,
      );
      users = [user, ...users];
      return user;
    });
  }

  @override
  Future<AdminUser> changeRole(int id, RoleName role) {
    roleChanges.add((id, role));
    return _write(() => _change(id, role: role.code), _missing(id));
  }

  @override
  Future<AdminUser> setActive(int id, {required bool active}) {
    activeChanges.add((id, active));
    return _write(() => _change(id, isActive: active), _missing(id));
  }

  @override
  Future<void> deleteUser(int id) {
    deletedIds.add(id);
    return _write(
      () => users = [
        for (final user in users)
          if (user.id != id) user,
      ],
      _missing(id),
    );
  }
}
