// P03 – Yetkiye göre gösterme
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/providers/permission_providers.dart';
import 'package:borsalig_mobile/providers/settings_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// [child]'ı sadece [permission] kodu olan kullanıcıya çizer (M6).
///
/// Bu bir güvenlik önlemi değildir, asıl kontrol backend'dedir. Geliştirici
/// modunda gizli öğe işaretli görünür; basınca backend'in 403'ü denenir (M11).
class PermissionGate extends ConsumerWidget {
  const PermissionGate({
    super.key,
    required this.permission,
    required this.child,
  });

  final String permission;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(permissionsProvider).contains(permission)) return child;
    if (!ref.watch(developerModeProvider)) return const SizedBox.shrink();

    final colors = AppColors.of(context);
    return Badge(
      label: const Text('geliştirici'),
      backgroundColor: colors.accent,
      textColor: colors.onAccent,
      child: child,
    );
  }
}
