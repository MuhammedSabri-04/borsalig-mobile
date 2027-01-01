// P12 – Rol yönetimi provider testleri
import 'dart:async';

import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/role.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/providers/permission_providers.dart';
import 'package:borsalig_mobile/providers/role_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_role_repository.dart';
import '../support/test_users.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');

void main() {
  late FakeAuthRepository auth;
  late FakeRoleRepository repository;
  late ProviderContainer container;
  late ProviderSubscription<Object?> page;

  /// Admin girişli, Roller sayfası açık.
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    FlutterSecureStorage.setMockInitialValues({'auth_token': 'token-1'});
    auth = FakeAuthRepository(user: admin);
    repository = FakeRoleRepository();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        roleRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    container.listen(authProvider, (_, _) {});
    await pumpEventQueue();
    auth.meRequests.clear();
    page = container.listen(roleSettingsProvider, (_, _) {});
    await pumpEventQueue();
  });

  Role role(String code) => container
      .read(roleSettingsProvider)
      .requireValue
      .roles
      .firstWhere((role) => role.code == code);

  Future<void> save(Role role, Set<String> codes) =>
      container.read(roleSettingsProvider.notifier).save(role, codes);

  /// Backend, Admin'in yeni yetkilerini `/users/me`'de de döner.
  void adminHas(Set<String> codes) => auth.user = User(
    id: admin.id,
    email: admin.email,
    displayName: admin.displayName,
    roleCode: admin.roleCode,
    permissions: codes,
  );

  test('FR-ROLE-01 roller ve yetki kodları birlikte okunur', () {
    final settings = container.read(roleSettingsProvider).requireValue;
    expect(
      [for (final role in settings.roles) role.permissions.length],
      [15, 10, 8, 1],
    );
    expect(settings.permissions, hasLength(22));
    expect((repository.roleRequests, repository.permissionRequests), (1, 1));
  });

  test('FR-ROLE-03 cevaptaki rol listedekinin yerine geçer', () async {
    await save(role('VIEWER'), {Permissions.leagueRead, Permissions.userRead});
    expect(repository.updates.single.roleId, 4);
    expect(repository.updates.single.codes, ['USER_READ', 'LEAGUE_READ']);
    expect(role('VIEWER').permissions, {'USER_READ', 'LEAGUE_READ'});
    expect(role('INVESTOR').permissions, investor.permissions);
    // Yeniden okunmaz, cevap yeter.
    expect(repository.roleRequests, 1);
  });

  test('FR-ROLE-03 hata ekrana fırlatılır, liste aynı kalır', () async {
    repository.writeError = _offline;
    await expectLater(save(role('VIEWER'), const {}), throwsA(same(_offline)));
    expect(role('VIEWER').permissions, {Permissions.leagueRead});
    await pumpEventQueue();
    expect(auth.meRequests, isEmpty);
  });

  test('FR-ROLE-03 sayfa yeniden açılınca roller yeniden okunur', () async {
    page.close();
    await pumpEventQueue();
    container.listen(roleSettingsProvider, (_, _) {});
    await pumpEventQueue();
    expect((repository.roleRequests, repository.permissionRequests), (2, 2));
  });

  test('FR-MOB-06 başka rol kaydedilince yetkiler yeniden okunmaz', () async {
    await save(role('INVESTOR'), {Permissions.leagueRead});
    await pumpEventQueue();
    expect(auth.meRequests, isEmpty);
  });

  test('FR-MOB-06 kendi rolü kaydedilince yetkiler bir kez okunur', () async {
    final codes = admin.permissions.difference({Permissions.reportRead});
    adminHas(codes);
    await save(role('ADMIN'), codes);
    await pumpEventQueue();
    expect(auth.meRequests, hasLength(1));
    expect(container.read(permissionsProvider), codes);
  });

  test('FR-MOB-06 sayfa kaydederken kapanırsa kayıt ve yetkilerin okunması '
      'tamamlanır', () async {
    final codes = admin.permissions.difference({Permissions.reportRead});
    adminHas(codes);
    repository.gate = Completer();
    final saving = save(role('ADMIN'), codes);
    page.close();
    await pumpEventQueue();
    expect(container.read(roleSettingsProvider.exists), isFalse);

    repository.gate!.complete();
    await saving;
    await pumpEventQueue();
    expect(repository.updates, hasLength(1));
    expect(auth.meRequests, hasLength(1));
    expect(container.read(permissionsProvider), codes);
  });
}
