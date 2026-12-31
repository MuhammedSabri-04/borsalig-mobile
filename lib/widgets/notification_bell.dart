// P09 – Bildirim zili ve okunmamış rozeti
import 'dart:async';

import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/providers/notification_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Bildirimler'i açar, üstünde okunmamış sayısını gösterir (FR-NTF-04).
class NotificationBell extends ConsumerWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // İlk okumada ve hatada değer yoktur, rozet çizilmez.
    final count = ref.watch(unreadCountProvider).value ?? 0;
    final label = count > 99 ? '99+' : '$count';
    return IconButton(
      tooltip: count > 0 ? 'Bildirimler, $count okunmamış' : 'Bildirimler',
      onPressed: () => unawaited(context.push(Routes.notifications)),
      // Yatay telefonda bant `AppBar` değildir, rengi kendisi verir.
      color: AppColors.of(context).onBand,
      iconSize: 26,
      icon: Badge(
        isLabelVisible: count > 0,
        // Rozet sağa doğru büyür. Uzun sayı sola kaydırılır ve yazı en fazla
        // 1,3 kat büyür, yoksa ekranın kenarından taşardı.
        offset: Offset(switch (label.length) {
          1 => 4,
          2 => 0,
          _ => -10,
        }, -8),
        label: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          // Sayıyı ekran okuyucuya `tooltip` söyler.
          child: ExcludeSemantics(child: Text(label)),
        ),
        child: const Icon(Icons.notifications_outlined),
      ),
    );
  }
}
