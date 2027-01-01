// P11 – Kullanıcı yönetimi provider'ları
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/admin_user.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/models/role_name.dart';
import 'package:borsalig_mobile/models/user_create_request.dart';
import 'package:borsalig_mobile/models/user_filter.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/providers/paged_notifier.dart';
import 'package:borsalig_mobile/repositories/impl/user_repository_impl.dart';
import 'package:borsalig_mobile/repositories/user_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final userRepositoryProvider = Provider<IUserRepository>(
  (ref) => UserRepositoryImpl(ref.watch(apiClientProvider)),
);

/// Kullanıcılar ekranının seçili süzgeci. Ekranın içinde değil burada durur:
/// detayda yapılan işlem, altta açık duran listeyi bununla bulur.
final userFilterProvider =
    NotifierProvider.autoDispose<UserFilterNotifier, UserFilter>(
      UserFilterNotifier.new,
    );

class UserFilterNotifier extends Notifier<UserFilter> {
  @override
  UserFilter build() => const UserFilter();

  void change(UserFilter filter) => state = filter;
}

/// Okunurken işlem yapılan verinin cevabı eskidir ve yeniden istenir. Yoksa
/// değiştirilen rol, geç gelen cevapla ekranda eski hâline dönerdi.
mixin _ReadAfterChange {
  /// İşlemlerden sonra yerinde yapılan değişiklikler.
  int _changes = 0;

  Future<T> _read<T>(Future<T> Function() request) async {
    while (true) {
      final before = _changes;
      final answer = await request();
      if (_changes == before) return answer;
    }
  }
}

/// Kullanıcılar, yeniden eskiye. `family`: her süzgecin kendi listesi vardır,
/// eski aramanın geç gelen cevabı ekrana ulaşmaz (FR-MOB-14). Periyodik
/// yenilenmez.
final usersProvider = AsyncNotifierProvider.autoDispose
    .family<UsersNotifier, PagedState<AdminUser>, UserFilter>(
      UsersNotifier.new,
    );

class UsersNotifier extends PagedNotifier<AdminUser> with _ReadAfterChange {
  UsersNotifier(this.filter);

  final UserFilter filter;

  @override
  Future<PageResult<AdminUser>> fetchPage(int page, int size) {
    final repository = ref.read(userRepositoryProvider);
    return _read(() => repository.getUsers(filter, page: page, size: size));
  }

  @override
  Object idOf(AdminUser item) => item.id;

  /// Satır yerinde değişir, kaydırma yeri bozulmaz. Rol süzgecine uymayan satır
  /// kalkmalı, yeniden uyan gelmelidir: ikisinde de liste baştan okunur.
  void replace(AdminUser user) {
    _changes++;
    final now = state.value;
    if (now == null) return;
    state = AsyncData(
      PagedState(
        items: [for (final item in now.items) item.id == user.id ? user : item],
        pages: now.pages,
        hasMore: now.hasMore,
        isLoadingMore: now.isLoadingMore,
        moreError: now.moreError,
      ),
    );
    final role = filter.roleCode;
    if (role == null) return;
    if (user.roleCode != role || !now.items.any((item) => item.id == user.id)) {
      unawaited(reload());
    }
  }
}

final userProvider = AsyncNotifierProvider.autoDispose
    .family<UserNotifier, AdminUser, int>(UserNotifier.new);

class UserNotifier extends AsyncNotifier<AdminUser> with _ReadAfterChange {
  UserNotifier(this.id);

  final int id;

  @override
  Future<AdminUser> build() async {
    final repository = ref.read(userRepositoryProvider);
    try {
      return await _read(() => repository.getUser(id));
    } on ApiException catch (e) {
      // Başka bir Admin silmiş: listedeki satırı da eskidir.
      if (e.status == 404 && ref.mounted) {
        ref.read(userActionsProvider).reloadList();
      }
      rethrow;
    }
  }

  void replace(AdminUser user) {
    _changes++;
    state = AsyncData(user);
  }
}

/// Kullanıcı ekleme, rol, aktiflik ve silme. Ekran kapansa da istek ve
/// sonrasındaki yenileme tamamlansın diye uygulamanın ömründedir.
final userActionsProvider = Provider<UserActions>(UserActions.new);

/// Her işlem isteği bir kez gönderir, hata ekrana fırlatılır. Cevabı gelmeyen
/// istek yapılmış olabilir: yinelenmez, veri yeniden okunur (M27).
class UserActions {
  UserActions(this._ref);

  final Ref _ref;

  IUserRepository get _repository => _ref.read(userRepositoryProvider);

  Future<void> create(UserCreateRequest request) async {
    try {
      await _repository.createUser(request);
      reloadList();
    } on ApiException catch (e) {
      if (e.isNetwork) reloadList();
      rethrow;
    }
  }

  Future<void> changeRole(int id, RoleName role) =>
      _update(id, () => _repository.changeRole(id, role));

  Future<void> setActive(int id, {required bool active}) =>
      _update(id, () => _repository.setActive(id, active: active));

  /// Detay ve satır, backend'in döndürdüğü kullanıcıyla değişir.
  Future<void> _update(int id, Future<AdminUser> Function() request) async {
    try {
      final user = await request();
      final detail = userProvider(id);
      if (_ref.read(detail.exists)) _ref.read(detail.notifier).replace(user);
      _openList?.replace(user);
    } on ApiException catch (e) {
      if (e.status == 404) reloadList();
      if (e.isNetwork) _reread(id);
      rethrow;
    }
  }

  /// Satırı backend'in cevabı kaldırır: silindiyse veya başka bir Admin zaten
  /// silmişse (404).
  Future<void> delete(AdminUser user) async {
    try {
      await _repository.deleteUser(user.id);
      _removeRow(user);
    } on ApiException catch (e) {
      if (e.status == 404) _removeRow(user);
      if (e.isNetwork) _reread(user.id);
      rethrow;
    }
  }

  /// Açık liste varsa baştan okur. Sonucun mesajı bunu beklemez.
  void reloadList() {
    if (_openList case final list?) unawaited(list.reload());
  }

  void _removeRow(AdminUser user) {
    if (_openList case final list?) unawaited(list.removeItem(user));
  }

  void _reread(int id) {
    reloadList();
    _ref.invalidate(userProvider(id));
  }

  /// Kullanıcılar ekranı açıksa onun listesi, değilse null.
  UsersNotifier? get _openList {
    if (!_ref.read(userFilterProvider.exists)) return null;
    final list = usersProvider(_ref.read(userFilterProvider));
    return _ref.read(list.exists) ? _ref.read(list.notifier) : null;
  }
}
