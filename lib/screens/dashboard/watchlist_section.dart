// P10 – Ana sayfa: takip ettiklerim
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/providers/watchlist_providers.dart';
import 'package:borsalig_mobile/screens/dashboard/home_section.dart';
import 'package:borsalig_mobile/widgets/instrument_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// İlk takip listesinin ilk varlıkları (FR-WCH-02).
class WatchlistSection extends ConsumerWidget {
  const WatchlistSection({super.key});

  static const _count = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void open() => context.push(Routes.watchlists);
    final value = ref.watch(watchlistsProvider);
    final items = value.value?.firstOrNull?.items ?? const [];
    return HomeSection(
      title: 'Takip ettiklerim',
      link: items.isEmpty ? null : HomeLink('Listeyi aç', open),
      value: value,
      onRetry: () => ref.invalidate(watchlistsProvider),
      builder: (_) => items.isEmpty
          ? HomeNote(
              'Takip listen boş.',
              action: OutlinedButton(
                onPressed: open,
                child: const Text('Takip listesi oluştur'),
              ),
            )
          : Column(
              children: [
                for (final item in items.take(_count))
                  InstrumentRow(
                    symbol: item.symbol,
                    name: item.name,
                    price: item.currentPrice,
                    isPassive: !item.active,
                    onTap: () =>
                        context.push(Routes.instrument(item.instrumentId)),
                  ),
              ],
            ),
    );
  }
}
