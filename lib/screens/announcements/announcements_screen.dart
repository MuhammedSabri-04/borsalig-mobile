// P10 – Duyurular ekranı
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/providers/announcement_providers.dart';
import 'package:borsalig_mobile/widgets/announcement_row.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/empty_state.dart';
import 'package:borsalig_mobile/widgets/paged_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Bütün duyurular, yeniden eskiye (FR-ANN-01, FR-MOB-14).
class AnnouncementsScreen extends ConsumerWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.watch(announcementsProvider.notifier);
    return Scaffold(
      appBar: const AppTopBar(title: 'Duyurular', showBack: true),
      body: SafeArea(
        top: false,
        bottom: false,
        child: PagedListView(
          value: ref.watch(announcementsProvider),
          itemBuilder: (context, item) => AnnouncementRow(
            announcement: item,
            onTap: () => context.push(Routes.announcement, extra: item),
          ),
          onLoadMore: notifier.loadMore,
          onRefresh: notifier.reload,
          onRetry: () => ref.invalidate(announcementsProvider),
          refreshMessage: 'Duyurular yenileniyor',
          staleMessage: 'Duyurular güncellenemiyor',
          empty: EmptyState(title: 'Henüz duyuru yok'),
        ),
      ),
    );
  }
}
