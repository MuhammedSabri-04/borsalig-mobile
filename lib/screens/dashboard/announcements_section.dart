// P10 – Ana sayfa: duyurular
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/providers/announcement_providers.dart';
import 'package:borsalig_mobile/screens/dashboard/home_section.dart';
import 'package:borsalig_mobile/widgets/announcement_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Son duyurular (FR-ANN-01).
class AnnouncementsSection extends ConsumerWidget {
  const AnnouncementsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(latestAnnouncementsProvider);
    final isEmpty = value.value?.isEmpty ?? true;
    return HomeSection(
      title: 'Duyurular',
      link: isEmpty
          ? null
          : HomeLink('Tümünü gör', () => context.push(Routes.announcements)),
      value: value,
      onRetry: () => ref.invalidate(latestAnnouncementsProvider),
      builder: (announcements) => isEmpty
          ? const HomeNote('Henüz duyuru yok')
          : Column(
              children: [
                for (final item in announcements)
                  AnnouncementRow(
                    announcement: item,
                    onTap: () => context.push(Routes.announcement, extra: item),
                  ),
              ],
            ),
    );
  }
}
