// P09 – Bildirim türünün simgesi ve açtığı ekran
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/models/app_notification.dart';
import 'package:borsalig_mobile/providers/alert_providers.dart';
import 'package:borsalig_mobile/providers/league_providers.dart';
import 'package:borsalig_mobile/providers/order_providers.dart';
import 'package:borsalig_mobile/providers/portfolio_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;

/// Bildirime dokununca açılan ekran. Cevapta kaydın id'si yoktur, türün genel
/// ekranı açılır.
class NotificationTarget {
  const NotificationTarget({
    required this.path,
    required this.permission,
    required this.providers,
    this.isTab = false,
  });

  final String path;

  /// Ekranın istediği yetki kodu.
  final String permission;

  /// Ekranın gösterdiği veri. Gitmeden önce geçersiz sayılır.
  final List<ProviderOrFamily> providers;

  /// Alt menüdeki sekme mi? Değilse sayfa bildirimlerin üstüne açılır.
  final bool isTab;

  /// Bilinmeyen türün ekranı yoktur.
  static NotificationTarget? of(NotificationType? type) => switch (type) {
    NotificationType.priceAlert => NotificationTarget(
      path: Routes.alerts,
      permission: Permissions.alertManage,
      providers: [alertsProvider],
    ),
    NotificationType.leagueFinished => NotificationTarget(
      path: Routes.leagues,
      permission: Permissions.leagueRead,
      providers: [leaguesProvider],
      isTab: true,
    ),
    NotificationType.orderFilled ||
    NotificationType.orderRejected => NotificationTarget(
      path: Routes.orders,
      permission: Permissions.portfolioRead,
      providers: [ordersProvider, tradesProvider],
    ),
    null => null,
  };
}

/// Türün simgesi ve rengi. Adı `AppNotification.typeLabel`'dır.
(IconData, Color) notificationIcon(
  BuildContext context,
  NotificationType? type,
) {
  final colors = AppColors.of(context);
  final neutral = Theme.of(context).colorScheme.onSurfaceVariant;
  return switch (type) {
    NotificationType.priceAlert => (Icons.notifications_outlined, neutral),
    NotificationType.leagueFinished => (Icons.emoji_events_outlined, neutral),
    NotificationType.orderFilled => (Icons.check_circle_outline, colors.profit),
    NotificationType.orderRejected => (Icons.error_outline, colors.loss),
    null => (Icons.info_outline, neutral),
  };
}
