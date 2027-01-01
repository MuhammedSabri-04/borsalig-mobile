// P13 – Piyasa yönetimi: duyurular
import 'dart:async';

import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/announcement.dart';
import 'package:borsalig_mobile/providers/announcement_providers.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/permission_providers.dart';
import 'package:borsalig_mobile/providers/settings_providers.dart';
import 'package:borsalig_mobile/widgets/action_bar.dart';
import 'package:borsalig_mobile/widgets/announcement_row.dart';
import 'package:borsalig_mobile/widgets/confirm_dialog.dart';
import 'package:borsalig_mobile/widgets/empty_state.dart';
import 'package:borsalig_mobile/widgets/paged_list_view.dart';
import 'package:borsalig_mobile/widgets/permission_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Bütün duyurular, satırda düzenleme ve silme (FR-ANN-02…05). Kodu olan
/// herkes herkesin duyurusunu değiştirir.
class AnnouncementsTab extends ConsumerStatefulWidget {
  const AnnouncementsTab({super.key});

  @override
  ConsumerState<AnnouncementsTab> createState() => _AnnouncementsTabState();
}

class _AnnouncementsTabState extends ConsumerState<AnnouncementsTab> {
  /// Silme cevabı beklenen duyurular.
  final _deleting = <int>{};

  Future<void> _delete(Announcement announcement) async {
    // Beklerken ekran kapanabilir, mesaj yine de gösterilir.
    final messages = ref.read(messageProvider.notifier);
    final actions = ref.read(announcementActionsProvider);
    final confirmed = await showConfirmDialog(
      context,
      title: 'Duyuru silinsin mi?',
      message: 'Bu işlem geri alınamaz.',
      confirmLabel: 'Duyuruyu sil',
      danger: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _deleting.add(announcement.id));
    try {
      await actions.delete(announcement);
      messages.show('Duyuru silindi');
    } on ApiException catch (e) {
      if (!e.handledBySession) messages.show(e.writeMessage);
    } finally {
      if (mounted) setState(() => _deleting.remove(announcement.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.watch(announcementsProvider.notifier);
    final isPinned = ActionBar.isPinned(context);
    final newAnnouncement = SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: () => context.push(Routes.newAnnouncement),
        child: const Text('Yeni duyuru'),
      ),
    );
    return SafeArea(
      top: false,
      child: Column(
        children: [
          Expanded(
            child: PagedListView(
              value: ref.watch(announcementsProvider),
              header: isPinned
                  ? null
                  : PermissionGate(
                      permission: Permissions.announcementCreate,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                        child: newAnnouncement,
                      ),
                    ),
              itemBuilder: (context, item) => AnnouncementRow(
                key: ValueKey(item.id),
                announcement: item,
                onTap: () => context.push(Routes.announcement, extra: item),
                actions: _actions(item),
              ),
              onLoadMore: notifier.loadMore,
              onRefresh: notifier.reload,
              onRetry: () => ref.invalidate(announcementsProvider),
              refreshMessage: 'Duyurular yenileniyor',
              staleMessage: 'Duyurular güncellenemiyor',
              empty: EmptyState(title: 'Henüz duyuru yok'),
            ),
          ),
          if (isPinned)
            PermissionGate(
              permission: Permissions.announcementCreate,
              child: ActionBar(child: newAnnouncement),
            ),
        ],
      ),
    );
  }

  List<Widget> _actions(Announcement announcement) {
    final owned = ref.watch(permissionsProvider);
    final developerMode = ref.watch(developerModeProvider);
    final isDeleting = _deleting.contains(announcement.id);
    return [
      for (final (code, button) in [
        (
          Permissions.announcementUpdate,
          TextButton(
            onPressed: isDeleting
                ? null
                : () => context.push(
                    Routes.editAnnouncement,
                    extra: announcement,
                  ),
            child: const Text('Düzenle'),
          ),
        ),
        (
          Permissions.announcementDelete,
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: isDeleting ? null : () => _delete(announcement),
            child: const Text('Sil'),
          ),
        ),
      ])
        if (developerMode || owned.contains(code))
          PermissionGate(permission: code, child: button),
    ];
  }
}
