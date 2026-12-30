// P05 – Durum rozeti
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

enum BadgeTone { green, yellow, red, gray }

/// Kısa durum metni. Anlamı renk değil metin taşır.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, required this.tone});

  final String label;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final (background, foreground) = switch (tone) {
      .green => (colors.badgeGreen, colors.onBadgeGreen),
      .yellow => (colors.badgeYellow, colors.onBadgeYellow),
      .red => (colors.badgeRed, colors.onBadgeRed),
      .gray => (colors.badgeGray, colors.onBadgeGray),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium!
            .copyWith(color: foreground),
      ),
    );
  }
}
