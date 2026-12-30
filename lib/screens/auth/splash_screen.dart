// P03 – Açılış ekranı
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    // AppBar olmadığı için durum çubuğunun rengi burada verilir.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: colors.band,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                children: [
                  Text(
                    'BorsaLig',
                    style: text.displayLarge!.copyWith(color: colors.onBand),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sanal parayla al sat, arkadaşlarını geç.',
                    textAlign: TextAlign.center,
                    style: text.bodyLarge!.copyWith(color: colors.onBandSoft),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
