// P04 – Gönder butonu
import 'package:borsalig_mobile/widgets/rank_bars_indicator.dart';
import 'package:flutter/material.dart';

/// İstek gönderen buton. [busy] iken kilitlenir: ikinci dokunuş istek atmaz.
class SubmitButton extends StatelessWidget {
  const SubmitButton({
    super.key,
    required this.label,
    required this.busyLabel,
    required this.busy,
    required this.onPressed,
    this.danger = false,
  });

  final String label;
  final String busyLabel;
  final bool busy;
  final VoidCallback onPressed;

  /// Geri alınamayan işlem: kırmızı çerçeveli çizilir.
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onPressed = busy ? null : this.onPressed;
    final child = busy
        ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RankBarsIndicator(onBand: !danger),
              const SizedBox(width: 12),
              Flexible(
                child: Semantics(liveRegion: true, child: Text(busyLabel)),
              ),
            ],
          )
        : Text(label);

    // Kilitliyken de renk aynı kalır, beklemeyi gösterge anlatır.
    return SizedBox(
      width: double.infinity,
      child: danger
          ? OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: scheme.error,
                disabledForegroundColor: scheme.error,
                side: BorderSide(color: scheme.error, width: 2),
              ),
              onPressed: onPressed,
              child: child,
            )
          : FilledButton(
              style: FilledButton.styleFrom(
                disabledBackgroundColor: scheme.primary,
                disabledForegroundColor: scheme.onPrimary,
              ),
              onPressed: onPressed,
              child: child,
            ),
    );
  }
}
