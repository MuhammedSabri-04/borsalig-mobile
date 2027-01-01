// P12 – Roller ve yetkiler ekranı
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/permission_group.dart';
import 'package:borsalig_mobile/models/role.dart';
import 'package:borsalig_mobile/models/role_name.dart';
import 'package:borsalig_mobile/models/role_settings.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/role_providers.dart';
import 'package:borsalig_mobile/screens/roles/permission_group_tile.dart';
import 'package:borsalig_mobile/widgets/action_bar.dart';
import 'package:borsalig_mobile/widgets/app_tabs.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/confirm_dialog.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/submit_button.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Rolün yetki listesini gösterir ve değiştirir (FR-ROLE-01…05).
class RolesScreen extends ConsumerStatefulWidget {
  const RolesScreen({super.key});

  @override
  ConsumerState<RolesScreen> createState() => _RolesScreenState();
}

class _RolesScreenState extends ConsumerState<RolesScreen> {
  int _tab = 0;

  /// Ekrandaki kutular. Null: dokunulmadı, rolün kendi listesi geçerlidir.
  /// Kaydedilmemiş seçim sadece burada durur, provider backend'dekini tutar.
  Set<String>? _selection;
  bool _saving = false;

  /// Kutular ilk hâline getirilirse değişiklik kalmaz. `==` kümelerin
  /// içeriğine bakmaz, `setEquals` bakar.
  bool _isChanged(Role role) =>
      _selection != null && !setEquals(_selection, role.permissions);

  void _toggle(Role role, String code, {required bool selected}) {
    final next = {..._selection ?? role.permissions};
    setState(
      () => _selection = selected ? (next..add(code)) : (next..remove(code)),
    );
  }

  Future<bool> _confirmDiscard(Role role) => showConfirmDialog(
    context,
    title: 'Değişiklikler kaybolacak',
    message: '${role.label} rolündeki değişiklikleri kaydetmedin.',
    confirmLabel: 'Değişiklikleri sil',
    danger: true,
  );

  Future<void> _selectTab(int index, Role current) async {
    if (_saving || index == _tab) return;
    if (_isChanged(current) && !await _confirmDiscard(current)) return;
    if (!mounted) return;
    setState(() {
      _tab = index;
      _selection = null;
    });
  }

  Future<void> _leave(Role role) async {
    if (await _confirmDiscard(role) && mounted) Navigator.pop(context);
  }

  Future<void> _save(Role role) async {
    if (_saving) return;
    // Beklerken ekran kapanabilir, mesaj yine de gösterilir.
    final messages = ref.read(messageProvider.notifier);
    setState(() => _saving = true);
    try {
      await ref.read(roleSettingsProvider.notifier).save(role, _selection!);
      messages.show('Yetkiler güncellendi');
      // Kutular artık cevaptaki role göre çizilir.
      if (mounted) _selection = null;
    } on ApiException catch (e) {
      if (!e.handledBySession) messages.show(e.writeMessage);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(roleSettingsProvider);
    final settings = value.value;
    final role = settings?.roles[_tab];
    final isChanged = role != null && _isChanged(role);
    return PopScope(
      // Kayıt sürerken sorulmaz: istek gitmiştir, uyarı onu durduramaz.
      canPop: !isChanged || _saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave(role!));
      },
      child: Scaffold(
        appBar: AppTopBar(
          title: 'Roller ve yetkiler',
          showBack: true,
          bottom: settings == null ? null : _tabs(settings),
        ),
        body: value.when(
          skipLoadingOnRefresh: false,
          loading: () => const SafeArea(top: false, child: LoadingView()),
          error: (error, _) => SafeArea(
            top: false,
            child: ErrorView(
              error: error,
              onRetry: () => ref.invalidate(roleSettingsProvider),
            ),
          ),
          data: (settings) => _permissions(settings, role!, isChanged),
        ),
      ),
    );
  }

  PreferredSizeWidget _tabs(RoleSettings settings) => PreferredSize(
    preferredSize: const Size.fromHeight(72),
    child: AppTabs(
      labels: [for (final role in settings.roles) _shortLabel(role)],
      counts: [for (final role in settings.roles) role.permissions.length],
      semanticLabels: [
        for (final role in settings.roles)
          '${role.label}, ${role.permissions.length} yetki',
      ],
      selected: _tab,
      onBand: true,
      onChanged: (index) => _selectTab(index, settings.roles[_tab]),
    ),
  );

  /// Dört sekme yan yana sığsın diye sadece burada kısaltılır.
  String _shortLabel(Role role) =>
      role.code == RoleName.marketManager.code ? 'Piyasa Yön.' : role.label;

  Widget _permissions(RoleSettings settings, Role role, bool isChanged) =>
      ActionBarBody(
        actions: ActionBar(
          child: SubmitButton(
            label: 'Kaydet',
            busyLabel: 'Kaydediliyor',
            busy: _saving,
            onPressed: isChanged ? () => _save(role) : null,
          ),
        ),
        children: [
          for (final group in PermissionGroup.values) ...[
            PermissionGroupTile(
              key: ValueKey((role.code, group)),
              group: group,
              role: role,
              permissions: settings.permissionsIn(group),
              selection: _selection ?? role.permissions,
              onChanged: _saving
                  ? null
                  : (code, {required selected}) =>
                        _toggle(role, code, selected: selected),
            ),
            if (group != PermissionGroup.values.last) const Divider(),
          ],
        ],
      );
}
