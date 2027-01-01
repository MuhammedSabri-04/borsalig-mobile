// P11 – Kullanıcı detayı ekranı
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/models/admin_user.dart';
import 'package:borsalig_mobile/models/role_name.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/providers/user_providers.dart';
import 'package:borsalig_mobile/screens/users/role_dialog.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/confirm_dialog.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/info_row.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/permission_gate.dart';
import 'package:borsalig_mobile/widgets/refresh_bar.dart';
import 'package:borsalig_mobile/widgets/submit_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Hesabın bilgileri; rol, aktiflik ve silme işlemleri (FR-USR-02, 04…07).
class UserDetailScreen extends ConsumerStatefulWidget {
  const UserDetailScreen({super.key, required this.id});

  final int id;

  @override
  ConsumerState<UserDetailScreen> createState() => _UserDetailScreenState();
}

enum _Operation { role, active, delete }

class _UserDetailScreenState extends ConsumerState<UserDetailScreen> {
  /// Cevabı beklenen işlem. Doluyken üç buton da kilitlidir.
  _Operation? _running;

  Future<void> _changeRole(AdminUser user) async {
    final role = await showRoleDialog(
      context,
      current: RoleName.fromCode(user.roleCode),
    );
    if (role == null || !mounted) return;
    await _run(
      _Operation.role,
      (actions) => actions.changeRole(user.id, role),
      done: 'Rol değiştirildi',
    );
  }

  Future<void> _setActive(AdminUser user, {required bool active}) async {
    if (!active) {
      final confirmed = await showConfirmDialog(
        context,
        title: '${user.displayName} pasifleştirilsin mi?',
        message:
            'Kullanıcı oturumdan çıkarılır, giriş yapamaz. '
            'Sonra yeniden aktifleştirebilirsin.',
        confirmLabel: 'Pasifleştir',
      );
      if (!confirmed || !mounted) return;
    }
    await _run(
      _Operation.active,
      (actions) => actions.setActive(user.id, active: active),
      done: active ? 'Kullanıcı aktifleştirildi' : 'Kullanıcı pasifleştirildi',
    );
  }

  Future<void> _delete(AdminUser user) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Kullanıcı silinsin mi?',
      message: '${user.displayName} silinir. Bu işlem geri alınamaz.',
      confirmLabel: 'Kullanıcıyı sil',
      danger: true,
    );
    if (!confirmed || !mounted) return;
    final isDeleted = await _run(
      _Operation.delete,
      (actions) => actions.delete(user),
      done: 'Kullanıcı silindi',
    );
    if (!isDeleted || !mounted) return;
    if (ModalRoute.isCurrentOf(context) ?? false) {
      context.pop();
    } else {
      // Beklerken zille başka sayfa açılmış: o kapanmaz, dönünce eski bilgiler
      // yerine "Kayıt bulunamadı" görünür.
      ref.invalidate(userProvider(widget.id));
    }
  }

  /// İsteği gönderir, sonucunu SnackBar'da söyler. Başarılıysa true döner.
  Future<bool> _run(
    _Operation operation,
    Future<void> Function(UserActions actions) request, {
    required String done,
  }) async {
    // Beklerken ekran kapanabilir, mesaj yine de gösterilir.
    final messages = ref.read(messageProvider.notifier);
    setState(() => _running = operation);
    try {
      await request(ref.read(userActionsProvider));
      messages.show(done);
      return true;
    } on ApiException catch (e) {
      if (!e.handledBySession) messages.show(e.writeMessage);
      return false;
    } finally {
      if (mounted) setState(() => _running = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = userProvider(widget.id);
    final value = ref.watch(provider);
    // Silinmiş kullanıcının eski bilgisi gösterilmez, diğer hatalarda kalır.
    final isMissing = switch (value) {
      AsyncValue(error: ApiException(status: 404)) => true,
      _ => false,
    };
    final user = isMissing ? null : value.value;
    return Scaffold(
      appBar: AppTopBar(
        title: user?.displayName ?? 'Kullanıcı',
        subtitle: user?.email,
        showBack: true,
      ),
      body: SafeArea(
        top: false,
        child: value.when(
          skipLoadingOnReload: true,
          skipLoadingOnRefresh: user != null,
          skipError: !isMissing,
          loading: () => const LoadingView(),
          error: (error, _) =>
              ErrorView(error: error, onRetry: () => ref.invalidate(provider)),
          data: (user) => _content(user, isStale: value.hasError),
        ),
      ),
    );
  }

  Widget _content(AdminUser user, {required bool isStale}) {
    final isMe =
        ref.watch(currentUserProvider.select((me) => me?.id)) == user.id;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isStale) const StaleBar(message: 'Kullanıcı güncellenemiyor'),
          InfoRow(
            label: 'Durum',
            value: user.isActive ? 'Aktif' : 'Pasif',
            tone: user.isActive ? .green : .gray,
          ),
          InfoRow(label: 'Rol', value: user.roleLabel),
          InfoRow(label: 'Kayıt', value: Formatters.dateTime(user.createdAt)),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: isMe
                ? const InfoBox(
                    message:
                        'Bu senin hesabın. '
                        "Adını ve şifreni Profil'den değiştirirsin.",
                    tone: InfoTone.gray,
                  )
                : _buttons(user),
          ),
        ],
      ),
    );
  }

  Widget _buttons(AdminUser user) => Column(
    children: [
      _Button(
        permission: Permissions.userUpdate,
        label: 'Rolü değiştir',
        busyLabel: 'Rol değiştiriliyor',
        operation: _Operation.role,
        running: _running,
        onPressed: () => _changeRole(user),
      ),
      _Button(
        permission: Permissions.userUpdate,
        label: user.isActive ? 'Pasifleştir' : 'Aktifleştir',
        busyLabel: user.isActive ? 'Pasifleştiriliyor' : 'Aktifleştiriliyor',
        operation: _Operation.active,
        running: _running,
        onPressed: () => _setActive(user, active: !user.isActive),
      ),
      _Button(
        permission: Permissions.userDelete,
        label: 'Kullanıcıyı sil',
        busyLabel: 'Kullanıcı siliniyor',
        operation: _Operation.delete,
        running: _running,
        onPressed: () => _delete(user),
      ),
    ],
  );
}

/// Yetkiye bağlı işlem butonu. Yetki yoksa boşluğu da kalmaz.
class _Button extends StatelessWidget {
  const _Button({
    required this.permission,
    required this.label,
    required this.busyLabel,
    required this.operation,
    required this.running,
    required this.onPressed,
  });

  final String permission;
  final String label;
  final String busyLabel;
  final _Operation operation;
  final _Operation? running;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => PermissionGate(
    permission: permission,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SubmitButton(
        label: label,
        busyLabel: busyLabel,
        busy: running == operation,
        outlined: true,
        danger: operation == _Operation.delete,
        onPressed: running == null ? onPressed : null,
      ),
    ),
  );
}
