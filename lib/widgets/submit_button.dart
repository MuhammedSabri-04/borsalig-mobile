// P04 – Gönder butonu, P11 – çerçeveli ve kilitli hâli, P12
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
    this.outlined = false,
  });

  final String label;
  final String busyLabel;
  final bool busy;

  /// Null: kilitli, çünkü ekranda başka bir işlem sürüyor veya kaydedilecek
  /// değişiklik yok.
  final VoidCallback? onPressed;

  /// Geri alınamayan işlem: kırmızı çerçeveli çizilir.
  final bool danger;

  /// Birincil olmayan işlem: çerçeveli çizilir.
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onPressed = busy ? null : this.onPressed;
    final isFilled = !danger && !outlined;
    final outline = danger ? scheme.error : scheme.primary;
    final child = busy
        ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RankBarsIndicator(onBand: isFilled),
              const SizedBox(width: 12),
              Flexible(
                child: Semantics(liveRegion: true, child: Text(busyLabel)),
              ),
            ],
          )
        : Text(label);

    // Beklerken de renk aynı kalır, beklemeyi gösterge anlatır.
    return SizedBox(
      width: double.infinity,
      child: isFilled
          ? FilledButton(
              style: FilledButton.styleFrom(
                disabledBackgroundColor: busy ? scheme.primary : null,
                disabledForegroundColor: busy ? scheme.onPrimary : null,
              ),
              onPressed: onPressed,
              child: child,
            )
          : OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: outline,
                disabledForegroundColor: busy ? outline : null,
                side: BorderSide(
                  color: busy || onPressed != null
                      ? outline
                      : scheme.outlineVariant,
                  width: 2,
                ),
              ),
              onPressed: onPressed,
              child: child,
            ),
    );
  }
}
