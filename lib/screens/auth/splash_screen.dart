// P03 – Açılış ekranı, P04 – çubuklar, bekleme ve hata
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/core/theme/app_theme.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/rank_bars_header.dart';
import 'package:borsalig_mobile/widgets/rank_bars_indicator.dart';
import 'package:borsalig_mobile/widgets/wake_up_hint.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Oturum bilinene kadar görünür. Sonraki sayfayı bu ekran değil router açar.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final error = switch (ref.watch(authProvider)) {
      AuthChecking(:final error) => error,
      SignedOut() || SignedIn() => null,
    };
    return Scaffold(
      backgroundColor: AppColors.of(context).band,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: RankBarsHeader(
              busy: error == null,
              compact: MediaQuery.sizeOf(context).height < 480,
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: SafeArea(
              top: false,
              child: error == null ? const _Waiting() : _Failed(error: error),
            ),
          ),
        ],
      ),
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(28),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const RankBarsIndicator(onBand: true),
        const SizedBox(height: 12),
        Semantics(
          liveRegion: true,
          child: Text(
            'Sunucuya bağlanılıyor',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge!
                .copyWith(color: AppColors.of(context).onBand),
          ),
        ),
        const WakeUpHint(active: true, onBand: true),
      ],
    ),
  );
}

class _Failed extends ConsumerWidget {
  const _Failed({required this.error});

  final ApiException error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.read(authProvider.notifier);
    // Zemin iki temada da koyu petroldür, yazılar koyu temanın renkleriyle
    // okunur.
    return Theme(
      data: AppTheme.dark,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ErrorView(error: error, onRetry: auth.restore),
          // İstek atmaz: sunucuya ulaşamayan kullanıcı başka hesapla girebilir.
          TextButton(
            onPressed: auth.discardSession,
            child: const Text('Çıkış yap'),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
