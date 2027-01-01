// P04 – Üst bant, P05 – başlığın altındaki alan, P06 – bantlar arasında çizgi
// kalmaz, P09 – zil, P10 – yükseklik dışarıdan okunur
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/widgets/notification_bell.dart';
import 'package:flutter/material.dart';

/// Girişli bütün ekranların üst bandı.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.showBack = false,
    this.actions = const [],
    this.showBell = true,
    this.bottom,
  });

  /// Başlık satırı. Durum çubuğu ve [bottom] dahil değildir.
  static const height = 74.0;

  final String title;
  final String? subtitle;
  final bool showBack;
  final List<Widget> actions;

  /// Form sayfalarında ve girişsiz ekranda zil yoktur.
  final bool showBell;

  /// Bandın içinde, başlığın altında duran alan (ör. arama kutusu).
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize =>
      Size.fromHeight(height + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    final bar = AppBar(
      toolbarHeight: height,
      automaticallyImplyLeading: false,
      leading: showBack
          ? IconButton(
              tooltip: 'Geri',
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(Icons.arrow_back),
            )
          : null,
      titleSpacing: showBack ? 0 : 20,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          if (subtitle != null)
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium!
                  .copyWith(color: AppColors.of(context).onBandSoft),
            ),
        ],
      ),
      actions: [...actions, if (showBell) const NotificationBell()],
      bottom: bottom,
    );
    // Bant bir piksel aşağı taşar: ekran ölçeği kesirliyse altındaki bantla
    // arasında ince, açık renkli bir çizgi görünürdü.
    return DecoratedBox(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: AppColors.of(context).band,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: bar,
    );
  }
}
