// P03 – Yetkiye göre gösterme, P04 – etiket Menü'de de kullanılır,
// P06 – etiket öğenin dışına taşmaz, P07 – öğenin genişliği korunur,
// P08 – dar öğede etiket küçülür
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
    return DeveloperBadge(child: child);
  }
}

/// Yetkisi olmayan ama geliştirici modunda görünen öğenin işareti.
class DeveloperBadge extends StatelessWidget {
  const DeveloperBadge({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    // Öğe, işaretsizken kaç dp genişse yine o kadardır.
    fit: StackFit.passthrough,
    children: [
      child,
      // Sağ kenara dayalıdır: ekranın kenarındaki öğede de kesilmez. Üst
      // banttaki simge gibi dar öğede küçülür, yanındakinin üstüne taşmaz.
      const PositionedDirectional(
        top: 0,
        start: 0,
        end: 4,
        child: IgnorePointer(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.topEnd,
            child: DeveloperTag(),
          ),
        ),
      ),
    ],
  );
}

/// "geliştirici" etiketi.
class DeveloperTag extends StatelessWidget {
  const DeveloperTag({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: colors.accent,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Text(
          'geliştirici',
          style: Theme.of(context).textTheme.labelSmall!
              .copyWith(color: colors.onAccent),
        ),
      ),
    );
  }
}
