// P04 – Bilgi kutusu
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

enum InfoTone { gray, yellow, red }

/// Renkli zeminde simge ve mesaj. Kırmızı tonu form hatasıdır.
class InfoBox extends StatelessWidget {
  const InfoBox({super.key, required this.message, required this.tone});

  final String message;
  final InfoTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final (background, foreground) = switch (tone) {
      InfoTone.gray => (colors.badgeGray, colors.onBadgeGray),
      InfoTone.yellow => (colors.badgeYellow, colors.onBadgeYellow),
      InfoTone.red => (colors.badgeRed, colors.onBadgeRed),
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              tone == InfoTone.red
                  ? Icons.warning_amber_outlined
                  : Icons.info_outline,
              size: 20,
              color: foreground,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium!
                    .copyWith(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
