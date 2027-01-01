// P12 – Rol yönetimi provider'ları
import 'dart:async';

import 'package:borsalig_mobile/models/role.dart';
import 'package:borsalig_mobile/models/role_settings.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/repositories/impl/role_repository_impl.dart';
import 'package:borsalig_mobile/repositories/role_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final roleRepositoryProvider = Provider<IRoleRepository>(
  (ref) => RoleRepositoryImpl(ref.watch(apiClientProvider)),
);

/// Roller ve yetki kodları. `autoDispose`: sayfa kapanınca atılır, her açılışta
/// yeniden okunur. Eldeki eski liste kaydedilseydi başka bir Admin'in
/// değişikliği silinirdi (FR-ROLE-03). Periyodik yenilenmez.
final roleSettingsProvider =
    AsyncNotifierProvider.autoDispose<RoleSettingsNotifier, RoleSettings>(
      RoleSettingsNotifier.new,
    );

class RoleSettingsNotifier extends AsyncNotifier<RoleSettings> {
  @override
  Future<RoleSettings> build() async {
    final repository = ref.watch(roleRepositoryProvider);
    // İki istek aynı anda gider. Biri hata alırsa sayfa açılmaz: eksik listeyle
    // kaydetmek yetki silerdi.
    final roles = repository.getRoles();
    final permissions = repository.getPermissions();
    await Future.wait([roles, permissions]);
    return RoleSettings(roles: await roles, permissions: await permissions);
  }

  /// [role]'ün yetkilerini [codes] yapar. Hata ekrana fırlatılır, liste
  /// değişmez.
  Future<void> save(Role role, Set<String> codes) async {
    // Beklerken sayfa kapanabilir, sonrası için gerekenler önceden alınır.
    final auth = ref.read(authProvider.notifier);
    final isOwnRole = ref.read(currentUserProvider)?.roleCode == role.code;
    final saved = await ref
        .read(roleRepositoryProvider)
        .updatePermissions(role.id, state.requireValue.ordered(codes));
    if (ref.mounted) state = AsyncData(state.requireValue.withRole(saved));
    // Kendi yetkileri de değişti: menü ve butonlar hemen güncellenir (FR-MOB-06).
    if (isOwnRole) unawaited(auth.refreshUser());
  }
}
