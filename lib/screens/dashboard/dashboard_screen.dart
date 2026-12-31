// P04 – Ana sayfa, ilk hâli, P08 – alarm kısayolu
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/confirm_dialog.dart';
import 'package:borsalig_mobile/widgets/submit_button.dart';
import 'package:borsalig_mobile/widgets/top_bar_shortcuts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Kullanıcının adı, rolü ve çıkış. Asıl içerik P10'da gelir.
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  bool _busy = false;

  Future<void> _logout() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Çıkış yapılsın mı?',
      message: 'Yeniden girmek için e-posta ve şifren gerekir.',
      confirmLabel: 'Çıkış yap',
      danger: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    // Login'i bu ekran açmaz: oturum kapanınca router açar.
    await ref.read(authProvider.notifier).logout();
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    return Scaffold(
      appBar: const AppTopBar(title: 'Ana sayfa', actions: [AlertsShortcut()]),
      body: user == null
          // Çıkışta ekran kapanana kadar bir an kullanıcısız çizilir.
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Merhaba, ${user.displayName}',
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  user.roleLabel,
                  style: theme.textTheme.bodyLarge!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                SubmitButton(
                  label: 'Çıkış yap',
                  busyLabel: 'Çıkış yapılıyor',
                  busy: _busy,
                  danger: true,
                  onPressed: _logout,
                ),
              ],
            ),
    );
  }
}
