// P04 – Sunucu uyanma metni
import 'dart:async';

import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// [active] kaldığı sürece 10 saniye sonra görünür, istek bitince kalkar
/// (FR-MOB-03). Ücretsiz sunucu uyuduğunda ilk cevap 1–2 dakika sürer.
class WakeUpHint extends StatefulWidget {
  const WakeUpHint({super.key, required this.active, this.onBand = false});

  final bool active;

  /// Petrol zemindeyse yazı açık renktir.
  final bool onBand;

  @override
  State<WakeUpHint> createState() => _WakeUpHintState();
}

class _WakeUpHintState extends State<WakeUpHint> {
  static const _delay = Duration(seconds: 10);

  Timer? _timer;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    if (widget.active) _start();
  }

  @override
  void didUpdateWidget(WakeUpHint oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active == oldWidget.active) return;
    _timer?.cancel();
    _visible = false;
    if (widget.active) _start();
  }

  void _start() =>
      _timer = Timer(_delay, () => setState(() => _visible = true));

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Semantics(
        liveRegion: true,
        child: Text(
          'Sunucu uyanıyor, bu 1–2 dakika sürebilir.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium!.copyWith(
            color: widget.onBand
                ? AppColors.of(context).onBandSoft
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
