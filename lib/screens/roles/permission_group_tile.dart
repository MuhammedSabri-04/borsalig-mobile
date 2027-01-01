// P12 – Yetki grubu
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/models/permission_group.dart';
import 'package:borsalig_mobile/models/permission_info.dart';
import 'package:borsalig_mobile/models/role.dart';
import 'package:borsalig_mobile/models/role_name.dart';
import 'package:flutter/material.dart';

/// Açılıp kapanan grup başlığı ve altında yetkilerin onay kutuları.
///
/// Seçili kodu olan grup açık başlar. Başlangıç hâli sadece ilk çizimde
/// okunur: rol değişince yeniden açılsın diye [key] role bağlı verilir.
class PermissionGroupTile extends StatelessWidget {
  const PermissionGroupTile({
    super.key,
    required this.group,
    required this.role,
    required this.permissions,
    required this.selection,
    required this.onChanged,
  });

  final PermissionGroup group;
  final Role role;

  /// Grubun yetkileri.
  final List<PermissionInfo> permissions;

  /// Rolün seçili bütün kodları, diğer gruplarınkiler de içindedir.
  final Set<String> selection;

  /// Null: kilitli, kaydetme sürüyor.
  final void Function(String code, {required bool selected})? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final count = permissions
        .where((permission) => selection.contains(permission.code))
        .length;
    return ExpansionTile(
      initiallyExpanded: count > 0,
      // Hazır çizgiler açılınca çıkar, yerine ekranın ayırıcısı kullanılır.
      shape: const Border(),
      collapsedShape: const Border(),
      minTileHeight: 56,
      tilePadding: const EdgeInsets.symmetric(horizontal: 20),
      title: Row(
        children: [
          Expanded(child: Text(group.label, style: theme.textTheme.titleSmall)),
          const SizedBox(width: 12),
          Text(
            '$count / ${permissions.length}',
            style: theme.textTheme.bodyMedium!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      children: [
        for (final permission in permissions) _row(theme, permission),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _row(ThemeData theme, PermissionInfo permission) {
    final code = permission.code;
    // Yetki kararı değil, backend kuralının gösterimi: Admin rolü bu kodu
    // kaybederse yetkiyi geri verecek kimse kalmazdı (INV-08, FR-ROLE-05).
    final isLocked =
        role.code == RoleName.admin.code && code == Permissions.roleManage;
    final onChanged = this.onChanged;
    final noteStyle = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return CheckboxListTile(
      value: isLocked || selection.contains(code),
      onChanged: isLocked || onChanged == null
          ? null
          : (value) => onChanged(code, selected: value!),
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: const EdgeInsets.only(left: 8, right: 20),
      minTileHeight: 54,
      title: Text(permission.description, style: theme.textTheme.bodyLarge),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(code, style: noteStyle),
          if (isLocked) Text('Admin bu yetkiyi kaybedemez', style: noteStyle),
        ],
      ),
    );
  }
}
