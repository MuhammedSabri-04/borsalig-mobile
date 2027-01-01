// P11 – Kullanıcı yönetimi provider testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/admin_user.dart';
import 'package:borsalig_mobile/models/role_name.dart';
import 'package:borsalig_mobile/models/user_create_request.dart';
import 'package:borsalig_mobile/models/user_filter.dart';
import 'package:borsalig_mobile/providers/user_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_user_repository.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');
const _rejected = ApiException(
  status: 422,
  code: '1004',
  message: 'Sistemde en az bir aktif Admin kalmalı',
);
const _request = UserCreateRequest(
  email: 'yeni@example.com',
  password: 'ornek-sifre',
  displayName: 'Yeni Kullanıcı',
  roleCode: 'VIEWER',
);
const _investors = UserFilter(roleCode: 'INVESTOR');

void main() {
  late FakeUserRepository repository;
  late ProviderContainer container;

  setUp(() {
    // 25 kullanıcı: 25, 20, 15, 10 ve 5 İzleyici, diğerleri Yatırımcı.
    repository = FakeUserRepository(
      users: [
        for (var id = 25; id > 0; id--)
          adminUser(id, role: id % 5 == 0 ? 'VIEWER' : 'INVESTOR'),
      ],
    );
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [userRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
  });

  UserActions actions() => container.read(userActionsProvider);

  /// Ekranın yaptığı gibi süzgeci ve onun listesini dinler.
  Future<void> openList([UserFilter filter = const UserFilter()]) async {
    container.listen(userFilterProvider, (_, _) {});
    container.read(userFilterProvider.notifier).change(filter);
    container.listen(usersProvider(filter), (_, _) {});
    await pumpEventQueue();
  }

  Future<void> openDetail(int id) async {
    container.listen(userProvider(id), (_, _) {});
    await pumpEventQueue();
  }

  List<AdminUser> rows([UserFilter filter = const UserFilter()]) =>
      container.read(usersProvider(filter)).requireValue.items;
  List<int> ids([UserFilter filter = const UserFilter()]) => [
    for (final user in rows(filter)) user.id,
  ];
  AdminUser row(int id, [UserFilter filter = const UserFilter()]) =>
      rows(filter).firstWhere((user) => user.id == id);
  AdminUser detail(int id) => container.read(userProvider(id)).requireValue;

  /// İstek tek kez gider ve hatası olduğu gibi fırlatılır.
  Future<void> expectFailure(
    Future<void> Function() action,
    ApiException error,
  ) async {
    repository.writeError = error;
    await expectLater(action(), throwsA(same(error)));
    await pumpEventQueue();
  }

  test('FR-USR-03 eklenince liste baştan okunur', () async {
    await openList();
    await container.read(usersProvider(const UserFilter()).notifier).loadMore();
    expect(ids(), hasLength(25));
    await actions().create(_request);
    await pumpEventQueue();
    expect(rows().first.displayName, 'Yeni Kullanıcı');
    expect(ids(), hasLength(20), reason: 'ilk sayfadan başlar');
    expect(repository.created, [_request]);
    expect(repository.listRequests, hasLength(3));
  });

  test('FR-USR-03 ekleme mesajı listenin okunmasını beklemez', () async {
    await openList();
    final gate = repository.gate = Completer<void>();
    final created = actions().create(_request);
    repository.gate = Completer();
    gate.complete();
    await created;
    expect(repository.listRequests, hasLength(2), reason: 'okuma sürüyor');
    expect(ids().first, 25);
  });

  test('FR-USR-03 reddedilen eklemede liste okunmaz, cevap gelmezse bir kez '
      'okunur', () async {
    await openList();
    await expectFailure(
      () => actions().create(_request),
      const ApiException(status: 409, message: 'Bu e-posta kayıtlı'),
    );
    expect(repository.listRequests, hasLength(1));
    await expectFailure(() => actions().create(_request), _offline);
    expect(repository.listRequests, hasLength(2));
    expect(repository.created, hasLength(2), reason: 'istek yinelenmez');
  });

  test('FR-USR-04 rol detayda ve satırda yerinde değişir', () async {
    await openList();
    await container.read(usersProvider(const UserFilter()).notifier).loadMore();
    await openDetail(24);
    await actions().changeRole(24, RoleName.marketManager);
    await pumpEventQueue();
    expect(detail(24).roleLabel, 'Piyasa Yöneticisi');
    expect(row(24).roleLabel, 'Piyasa Yöneticisi');
    expect(repository.roleChanges, [(24, RoleName.marketManager)]);
    expect(repository.listRequests, hasLength(2), reason: 'liste okunmaz');
    expect(repository.detailIds, [24], reason: 'detay okunmaz');
    expect(ids(), hasLength(25), reason: 'yüklü ikinci sayfa kalır');
  });

  test('FR-USR-04 rol süzgecine uymayan satır kalkar, geri alınınca '
      'gelir', () async {
    await openList(_investors);
    expect(ids(_investors), contains(24));
    await actions().changeRole(24, RoleName.viewer);
    await pumpEventQueue();
    expect(ids(_investors), isNot(contains(24)));
    expect(repository.listRequests, hasLength(2));

    await actions().changeRole(24, RoleName.investor);
    await pumpEventQueue();
    expect(ids(_investors), contains(24));
    expect(repository.listRequests, hasLength(3));
    expect(repository.listRequests.last.filter, _investors);
  });

  test('FR-USR-05 aktiflik süzgeçli listede de yerinde değişir', () async {
    await openList(_investors);
    await openDetail(24);
    for (final active in [false, true]) {
      await actions().setActive(24, active: active);
      await pumpEventQueue();
      expect(detail(24).isActive, active);
      expect(row(24, _investors).isActive, active);
    }
    expect(repository.activeChanges, [(24, false), (24, true)]);
    expect(repository.listRequests, hasLength(1));
  });

  test('FR-USR-06 backend reddederse hiçbir şey değişmez ve okunmaz', () async {
    await openList();
    await openDetail(24);
    await expectFailure(
      () => actions().changeRole(24, RoleName.viewer),
      _rejected,
    );
    await expectFailure(
      () => actions().setActive(24, active: false),
      _rejected,
    );
    await expectFailure(() => actions().delete(adminUser(24)), _rejected);
    expect(detail(24).roleCode, 'INVESTOR');
    expect(detail(24).isActive, isTrue);
    expect(ids(), contains(24));
    expect(repository.listRequests, hasLength(1));
    expect(repository.detailIds, [24]);
  });

  test('FR-USR-07 silinen satır kalkar, liste yeniden okunmaz', () async {
    await openList();
    await actions().delete(adminUser(24));
    await pumpEventQueue();
    expect(repository.deletedIds, [24]);
    expect(ids(), isNot(contains(24)));
    expect(repository.listRequests, hasLength(1));

    // Kalan sayfada kimse atlanmaz.
    await container.read(usersProvider(const UserFilter()).notifier).loadMore();
    await container.read(usersProvider(const UserFilter()).notifier).loadMore();
    expect(ids(), [
      for (var id = 25; id > 0; id--)
        if (id != 24) id,
    ]);
  });

  test('FR-USR-07 zaten silinmiş kullanıcının satırı da kalkar', () async {
    await openList();
    await expectFailure(() => actions().delete(adminUser(24)), userNotFound);
    expect(ids(), isNot(contains(24)));
    expect(repository.listRequests, hasLength(1));
  });

  test('FR-USR-04 kullanıcı silinmişse rol ve aktiflik hatasında liste '
      'yenilenir', () async {
    await openList();
    await openDetail(24);
    repository.users = [
      for (final user in repository.users)
        if (user.id != 24) user,
    ];
    await expectFailure(
      () => actions().changeRole(24, RoleName.viewer),
      userNotFound,
    );
    expect(ids(), isNot(contains(24)));
    expect(repository.listRequests, hasLength(2));
    await expectFailure(
      () => actions().setActive(24, active: false),
      userNotFound,
    );
    expect(repository.listRequests, hasLength(3));
    expect(repository.detailIds, [24], reason: 'detay okunmaz');
  });

  test('FR-USR-07 cevap gelmezse istek yinelenmez, liste ve detay yeniden '
      'okunur', () async {
    await openList();
    await openDetail(24);
    for (final action in [
      () => actions().delete(adminUser(24)),
      () => actions().changeRole(24, RoleName.viewer),
      () => actions().setActive(24, active: false),
    ]) {
      final lists = repository.listRequests.length;
      final details = repository.detailIds.length;
      await expectFailure(action, _offline);
      expect(repository.listRequests, hasLength(lists + 1));
      expect(repository.detailIds, hasLength(details + 1));
    }
    expect(repository.deletedIds, [24]);
    expect(repository.roleChanges, hasLength(1));
    expect(repository.activeChanges, hasLength(1));
  });

  test('FR-USR-04 işlemden önce yola çıkan okuma eski rolü geri '
      'getirmez', () async {
    await openList();
    await openDetail(24);
    // Liste ve detay okunurken rol değişir, okumaların cevabı sonra gelir.
    final gate = repository.gate = Completer<void>();
    final reload = container
        .read(usersProvider(const UserFilter()).notifier)
        .reload();
    container.invalidate(userProvider(24));
    await pumpEventQueue();
    expect(repository.detailIds, [24, 24]);
    repository.gate = null;
    await actions().changeRole(24, RoleName.viewer);
    gate.complete();
    await reload;
    await pumpEventQueue();
    expect(detail(24).roleCode, 'VIEWER');
    expect(row(24).roleCode, 'VIEWER');
  });

  test('FR-USR-02 detay bulunamazsa hata görünür, liste yenilenir', () async {
    await openList();
    repository.users = [
      for (final user in repository.users)
        if (user.id != 24) user,
    ];
    await openDetail(24);
    expect(container.read(userProvider(24)).error, same(userNotFound));
    expect(ids(), isNot(contains(24)));
    expect(repository.listRequests, hasLength(2));
  });

  test('FR-USR-02 detay başka bir hata alırsa liste okunmaz', () async {
    await openList();
    repository.error = _offline;
    await openDetail(24);
    expect(container.read(userProvider(24)).error, same(_offline));
    expect(repository.listRequests, hasLength(1));
  });

  test('FR-USR-07 liste ve detay kapalıysa işlem yine tamamlanır, hiçbir şey '
      'okunmaz', () async {
    await actions().create(_request);
    await actions().changeRole(24, RoleName.viewer);
    await actions().setActive(24, active: false);
    await actions().delete(adminUser(24));
    await expectFailure(() => actions().delete(adminUser(23)), _offline);
    expect(repository.deletedIds, [24, 23]);
    expect(repository.listRequests, isEmpty);
    expect(repository.detailIds, isEmpty);
  });
}
