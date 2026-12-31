// P09 – Bildirim satırı
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/models/app_notification.dart';
import 'package:borsalig_mobile/screens/notifications/notification_target.dart';
import 'package:flutter/material.dart';

/// Bir bildirim: tür simgesi, başlık, metin ve zaman. Okunmamışsa başlık kalın,
/// solda nokta (FR-NTF-01).
class NotificationRow extends StatelessWidget {
  const NotificationRow({
    super.key,
    required this.notification,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final styles = theme.textTheme;
    final (icon, color) = notificationIcon(context, notification.type);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      // Ekran okuyucu satırı tek cümle okur.
      child: MergeSemantics(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 12, 20, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Okunmuş satırda da yer tutar, simgeler aynı hizada kalır.
                SizedBox(
                  width: 20,
                  height: 24,
                  child: notification.isRead ? null : const _UnreadDot(),
                ),
                Icon(
                  icon,
                  size: 24,
                  color: color,
                  semanticLabel: notification.typeLabel,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification.title,
                        style: notification.isRead
                            ? styles.bodyLarge
                            : styles.titleSmall,
                      ),
                      Text(notification.body, style: styles.bodyMedium),
                      const SizedBox(height: 2),
                      Text(
                        Formatters.shortDateTime(notification.createdAt),
                        style: styles.bodySmall!.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UnreadDot extends StatelessWidget {
  const _UnreadDot();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'okunmamış',
    child: Center(
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          shape: BoxShape.circle,
        ),
      ),
    ),
  );
}
