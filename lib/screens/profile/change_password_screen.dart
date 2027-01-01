// P10 – Şifre değiştirme ekranı
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/utils/validators.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/widgets/app_text_field.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/submit_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Şifreler sadece bu formda ve istek gövdesinde bulunur (NFR-MOB-04).
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  static const _fields = {'oldPassword', 'newPassword'};

  final _formKey = GlobalKey<FormState>();
  final _old = TextEditingController();
  final _new = TextEditingController();
  final _repeat = TextEditingController();
  bool _busy = false;
  Map<String, String> _fieldErrors = const {};
  String? _error;

  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _fieldErrors = const {};
      _error = null;
    });
    if (!_formKey.currentState!.validate()) return;
    final messages = ref.read(messageProvider.notifier);
    setState(() => _busy = true);
    try {
      await ref
          .read(authProvider.notifier)
          .changePassword(oldPassword: _old.text, newPassword: _new.text);
      if (!mounted) return;
      messages.show('Şifren değiştirildi');
      context.pop();
    } on ApiException catch (e) {
      if (mounted) _showError(e);
    }
  }

  void _showError(ApiException e) => setState(() {
    _busy = false;
    if (e.handledBySession) return;
    // 422 tek bir nedenden gelir: eski şifre yanlıştır (FR-AUTH-14).
    _fieldErrors = e.status == 422 ? {'oldPassword': e.message} : e.fieldErrors;
    _error = _fieldErrors.keys.any(_fields.contains) ? null : e.writeMessage;
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const AppTopBar(
      title: 'Şifre değiştir',
      showBack: true,
      showBell: false,
    ),
    body: SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(key: _formKey, child: _form()),
          ),
        ),
      ),
    ),
  );

  Widget _form() => Column(
    children: [
      AppTextField(
        label: 'Eski şifre',
        controller: _old,
        obscure: true,
        enabled: !_busy,
        errorText: _fieldErrors['oldPassword'],
        validator: Validators.oldPassword,
        autofillHints: const [AutofillHints.password],
      ),
      const SizedBox(height: 14),
      AppTextField(
        label: 'Yeni şifre',
        helper: 'En az 8 karakter',
        controller: _new,
        obscure: true,
        enabled: !_busy,
        errorText: _fieldErrors['newPassword'],
        validator: Validators.newPassword,
        autofillHints: const [AutofillHints.newPassword],
      ),
      const SizedBox(height: 14),
      AppTextField(
        label: 'Yeni şifre (tekrar)',
        controller: _repeat,
        obscure: true,
        enabled: !_busy,
        validator: (value) => Validators.passwordRepeat(value, _new.text),
        textInputAction: TextInputAction.done,
        autofillHints: const [AutofillHints.newPassword],
        onSubmitted: _submit,
      ),
      const SizedBox(height: 14),
      if (_error case final error?) ...[
        InfoBox(message: error, tone: InfoTone.red),
        const SizedBox(height: 14),
      ],
      SubmitButton(
        label: 'Şifreyi değiştir',
        busyLabel: 'Şifre değiştiriliyor',
        busy: _busy,
        onPressed: _submit,
      ),
    ],
  );
}
