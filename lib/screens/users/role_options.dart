// P11 – Rol seçenekleri
import 'package:borsalig_mobile/models/role_name.dart';
import 'package:flutter/material.dart';

/// Dört rol, her birinin altında açıklaması. Ekleme formu ve rol diyaloğu
/// kullanır.
class RoleOptions extends StatelessWidget {
  const RoleOptions({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  /// Null: hiçbiri seçili değil (uygulamanın tanımadığı rol).
  final RoleName? selected;

  /// Null: kilitli.
  final ValueChanged<RoleName>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // `RadioGroup` seçili değeri tutar, altındaki seçenekler ona bakar.
    return RadioGroup<RoleName>(
      groupValue: selected,
      onChanged: (role) {
        if (role != null) onChanged?.call(role);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final role in RoleName.values)
            RadioListTile<RoleName>(
              value: role,
              enabled: onChanged != null,
              contentPadding: const EdgeInsets.only(left: 8, right: 20),
              title: Text(role.label, style: theme.textTheme.bodyLarge),
              subtitle: Text(
                role.description,
                style: theme.textTheme.bodySmall!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
