// P08 – Üst bant kısayolları
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/widgets/permission_gate.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Takip ettiklerim'i açar. Yetkisi olmayanda çizilmez.
class WatchlistShortcut extends StatelessWidget {
  const WatchlistShortcut({super.key});

  @override
  Widget build(BuildContext context) => const PermissionGate(
    permission: Permissions.watchlistManage,
    child: _Shortcut(
      tooltip: 'Takip ettiklerim',
      icon: Icons.star_outline,
      route: Routes.watchlists,
    ),
  );
}

/// Fiyat alarmlarını açar. Yetkisi olmayanda çizilmez.
class AlertsShortcut extends StatelessWidget {
  const AlertsShortcut({super.key});

  @override
  Widget build(BuildContext context) => const PermissionGate(
    permission: Permissions.alertManage,
    child: _Shortcut(
      tooltip: 'Fiyat alarmları',
      icon: Icons.alarm,
      route: Routes.alerts,
    ),
  );
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.tooltip,
    required this.icon,
    required this.route,
  });

  final String tooltip;
  final IconData icon;
  final String route;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: () => context.push(route),
    // Yatay telefonda bant `AppBar` değildir, rengi kendisi verir.
    color: AppColors.of(context).onBand,
    iconSize: 26,
    icon: Icon(icon),
  );
}
