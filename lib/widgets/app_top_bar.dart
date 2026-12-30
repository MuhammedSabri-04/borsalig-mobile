// P04 – Üst bant
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Girişli bütün ekranların üst bandı.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.showBack = false,
    this.actions = const [],
  });

  static const _height = 74.0;

  final String title;
  final String? subtitle;
  final bool showBack;
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    return AppBar(
      toolbarHeight: _height,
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
      actions: actions,
    );
  }
}
