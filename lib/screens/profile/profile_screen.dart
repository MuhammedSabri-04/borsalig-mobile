// P10 – Profil ekranı
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/core/utils/validators.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/widgets/action_bar.dart';
import 'package:borsalig_mobile/widgets/app_text_field.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/confirm_dialog.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/info_row.dart';
import 'package:borsalig_mobile/widgets/link_row.dart';
import 'package:borsalig_mobile/widgets/submit_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Hesap bilgileri, ad değiştirme ve çıkış (FR-AUTH-12, 13, 15).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    return Scaffold(
      appBar: const AppTopBar(title: 'Profil', showBack: true),
      // Çıkışta ekran kapanana kadar bir an kullanıcısız çizilir.
      body: user == null
          ? null
          : ActionBarBody(
              actions: const ActionBar(child: _LogoutButton()),
              children: [
                _NameForm(displayName: user.displayName),
                const Divider(),
                InfoRow(label: 'E-posta', value: user.email),
                InfoRow(label: 'Rol', value: user.roleLabel),
                LinkRow(
                  label: 'Şifre değiştir',
                  icon: Icons.lock_outline,
                  onTap: () => context.push(Routes.changePassword),
                ),
              ],
            ),
    );
  }
}

class _NameForm extends ConsumerStatefulWidget {
  const _NameForm({required this.displayName});

  final String displayName;

  @override
  ConsumerState<_NameForm> createState() => _NameFormState();
}

class _NameFormState extends ConsumerState<_NameForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.displayName);
  bool _busy = false;
  ApiException? _failure;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() => _failure = null);
    if (!_formKey.currentState!.validate()) return;
    final name = _name.text.trim();
    final messages = ref.read(messageProvider.notifier);
    setState(() => _busy = true);
    try {
      await ref.read(authProvider.notifier).updateDisplayName(name);
      // Cevap beklenirken çıkış yapıldıysa söylenecek bir şey yoktur.
      if (!mounted) return;
      _name.text = name;
      messages.show('Adın güncellendi');
    } on ApiException catch (e) {
      if (mounted) setState(() => _failure = e.handledBySession ? null : e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fieldError = _failure?.fieldErrors['displayName'];
    final error = fieldError == null ? _failure?.writeMessage : null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            AppTextField(
              label: 'Görünen ad',
              controller: _name,
              enabled: !_busy,
              errorText: fieldError,
              validator: Validators.displayName,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.name],
              onSubmitted: _submit,
            ),
            const SizedBox(height: 14),
            if (error != null) ...[
              InfoBox(message: error, tone: InfoTone.red),
              const SizedBox(height: 14),
            ],
            SubmitButton(
              label: 'Kaydet',
              busyLabel: 'Kaydediliyor',
              busy: _busy,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class _LogoutButton extends ConsumerStatefulWidget {
  const _LogoutButton();

  @override
  ConsumerState<_LogoutButton> createState() => _LogoutButtonState();
}

class _LogoutButtonState extends ConsumerState<_LogoutButton> {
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
  Widget build(BuildContext context) => SubmitButton(
    label: 'Çıkış yap',
    busyLabel: 'Çıkış yapılıyor',
    busy: _busy,
    danger: true,
    onPressed: _logout,
  );
}
