// P03 – Yükleme görünümü
import 'package:borsalig_mobile/widgets/rank_bars_indicator.dart';
import 'package:borsalig_mobile/widgets/skeleton_row.dart';
import 'package:flutter/material.dart';

/// İlk yükleme. [skeleton] verilirse o kadar iskelet satır, verilmezse ortada
/// gösterge ve metin çizilir.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message = 'Yükleniyor', this.skeleton});

  final String message;
  final int? skeleton;

  @override
  Widget build(BuildContext context) {
    final rows = skeleton;
    if (rows != null) {
      return Semantics(
        liveRegion: true,
        label: message,
        child: ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: rows,
          itemBuilder: (context, _) => const SkeletonRow(),
        ),
      );
    }

    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const RankBarsIndicator(),
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
