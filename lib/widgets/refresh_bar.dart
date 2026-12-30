// P05 – Yenileme şeritleri
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/widgets/rank_bars_indicator.dart';
import 'package:flutter/material.dart';

/// Liste aşağı çekilince üstte açılan şerit. Eski veri ekranda kalır.
class RefreshBar extends StatelessWidget {
  const RefreshBar({super.key, this.message = 'Fiyatlar yenileniyor'});

  final String message;

  @override
  Widget build(BuildContext context) =>
      _Bar(minHeight: 64, message: message, leading: const RankBarsIndicator());
}

/// Periyodik yenileme hata alınca çıkan ince şerit. Son veri ekranda kalır.
class StaleBar extends StatelessWidget {
  const StaleBar({super.key, this.message = 'Fiyatlar güncellenemiyor'});

  final String message;

  @override
  Widget build(BuildContext context) => _Bar(
    minHeight: 36,
    message: message,
    leading: Icon(
      Icons.cloud_off_outlined,
      size: 18,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.minHeight,
    required this.message,
    required this.leading,
  });

  final double minHeight;
  final String message;
  final Widget leading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      constraints: BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      color: AppColors.of(context).surfaceSoft,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          leading,
          const SizedBox(width: 12),
          Flexible(
            child: Semantics(
              liveRegion: true,
              child: Text(
                message,
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
