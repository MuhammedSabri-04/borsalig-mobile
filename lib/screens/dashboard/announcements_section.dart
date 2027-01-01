// P10 – Ana sayfa: duyurular, P13 – "Yeni duyuru"
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/providers/announcement_providers.dart';
import 'package:borsalig_mobile/screens/dashboard/home_section.dart';
import 'package:borsalig_mobile/widgets/announcement_row.dart';
import 'package:borsalig_mobile/widgets/permission_gate.dart';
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSection(
          title: 'Duyurular',
          link: isEmpty
              ? null
              : HomeLink(
                  'Tümünü gör',
                  () => context.push(Routes.announcements),
                ),
          value: value,
          onRetry: () => ref.invalidate(latestAnnouncementsProvider),
          builder: (announcements) => isEmpty
              ? const HomeNote('Henüz duyuru yok')
              : Column(
                  children: [
                    for (final item in announcements)
                      AnnouncementRow(
                        announcement: item,
                        onTap: () =>
                            context.push(Routes.announcement, extra: item),
                      ),
                  ],
                ),
        ),
        PermissionGate(
          permission: Permissions.announcementCreate,
          child: Padding(
            // Butonun kendi boşluğuyla yazısı satırların metniyle hizalanır.
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
            child: TextButton(
              onPressed: () => context.push(Routes.newAnnouncement),
              child: const Text('Yeni duyuru'),
            ),
          ),
        ),
      ],
    );
  }
}
