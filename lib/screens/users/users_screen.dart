// P11 – Kullanıcılar ekranı
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/role_name.dart';
import 'package:borsalig_mobile/models/user_filter.dart';
import 'package:borsalig_mobile/providers/user_providers.dart';
import 'package:borsalig_mobile/screens/users/user_row.dart';
import 'package:borsalig_mobile/widgets/action_bar.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/empty_state.dart';
import 'package:borsalig_mobile/widgets/paged_list_view.dart';
import 'package:borsalig_mobile/widgets/permission_gate.dart';
import 'package:borsalig_mobile/widgets/search_field.dart';
import 'package:borsalig_mobile/widgets/select_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Hesaplar, yeniden eskiye; arama ve rol süzgeci (FR-USR-01).
class UsersScreen extends ConsumerStatefulWidget {
  const UsersScreen({super.key});

  @override
  ConsumerState<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends ConsumerState<UsersScreen> {
  final _search = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Yazılmış ama henüz istenmemiş arama metni her seçimde birlikte uygulanır.
  void _apply(UserFilter filter) {
    final next = filter.withQuery(_search.text);
    if (next == ref.read(userFilterProvider)) return;
    if (_scroll.hasClients) _scroll.jumpTo(0);
    ref.read(userFilterProvider.notifier).change(next);
  }

  void _clearAll() {
    _search.clear();
    _apply(const UserFilter());
  }

  void _open(String route) {
    // Klavye kapanır, yoksa geri dönünce kendiliğinden yeniden açılırdı.
    FocusScope.of(context).unfocus();
    context.push(route);
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(userFilterProvider);
    final list = usersProvider(filter);
    final notifier = ref.watch(list.notifier);
    final isPinned = ActionBar.isPinned(context);
    final newUser = SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: () => _open(Routes.newUser),
        child: const Text('Kullanıcı ekle'),
      ),
    );
    return Scaffold(
      appBar: AppTopBar(
        title: 'Kullanıcılar',
        showBack: true,
        bottom: SearchField(
          controller: _search,
          hint: 'Ad veya e-posta ara',
          onSearch: () => _apply(ref.read(userFilterProvider)),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: PagedListView(
                value: ref.watch(list),
                controller: _scroll,
                header: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SelectMenu<String?>(
                      label: 'Rol',
                      options: [
                        const SelectOption(null, 'Tüm roller'),
                        for (final role in RoleName.values)
                          SelectOption(role.code, role.label),
                      ],
                      selected: filter.roleCode,
                      onChanged: (code) => _apply(filter.withRole(code)),
                    ),
                    const Divider(),
                    if (!isPinned)
                      PermissionGate(
                        permission: Permissions.userCreate,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                          child: newUser,
                        ),
                      ),
                  ],
                ),
                itemBuilder: (context, user) => UserRow(
                  key: ValueKey(user.id),
                  user: user,
                  onTap: () => _open(Routes.user(user.id)),
                ),
                onLoadMore: notifier.loadMore,
                onRefresh: notifier.reload,
                onRetry: () => ref.invalidate(list),
                refreshMessage: 'Kullanıcılar yenileniyor',
                staleMessage: 'Kullanıcılar güncellenemiyor',
                empty: EmptyState(
                  title: 'Aramana uyan kullanıcı yok',
                  message:
                      'Başka bir ad veya e-posta dene ya da süzgeci temizle.',
                  actions: [
                    OutlinedButton(
                      onPressed: _clearAll,
                      child: const Text('Süzgeci temizle'),
                    ),
                  ],
                ),
              ),
            ),
            if (isPinned)
              PermissionGate(
                permission: Permissions.userCreate,
                child: ActionBar(child: newUser),
              ),
          ],
        ),
      ),
    );
  }
}
