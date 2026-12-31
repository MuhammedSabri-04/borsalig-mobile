// P04 – Kayıt ekranı, P09 – zil yok
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/utils/validators.dart';
import 'package:borsalig_mobile/models/register_request.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/widgets/app_text_field.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/submit_button.dart';
import 'package:borsalig_mobile/widgets/wake_up_hint.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Giriş ekranının üstüne açılır.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  static const _fields = {'displayName', 'email', 'password'};

  final _formKey = GlobalKey<FormState>();
  final _displayName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  Map<String, String> _fieldErrors = const {};
  String? _error;

  @override
  void dispose() {
    _displayName.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _fieldErrors = const {};
      _error = null;
    });
    try {
      // Kayıt aynı zamanda giriştir: router Ana sayfa'yı açar.
      await ref
          .read(authProvider.notifier)
          .register(
            RegisterRequest(
              displayName: _displayName.text.trim(),
              email: _email.text.trim(),
              password: _password.text,
            ),
          );
    } on ApiException catch (e) {
      if (mounted) _showError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showError(ApiException e) => setState(() {
    // 409 tek bir nedenden gelir: e-posta kayıtlıdır (FR-AUTH-03).
    _fieldErrors = e.status == 409 ? {'email': e.message} : e.fieldErrors;
    _error = _fieldErrors.keys.any(_fields.contains) ? null : e.message;
  });

  @override
  Widget build(BuildContext context) => _RegisterPage(
    busy: _busy,
    form: AutofillGroup(
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            AppTextField(
              label: 'Görünen ad',
              helper: 'Lig arkadaşların seni bu adla görür.',
              controller: _displayName,
              enabled: !_busy,
              errorText: _fieldErrors['displayName'],
              validator: Validators.displayName,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.name],
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'E-posta',
              controller: _email,
              enabled: !_busy,
              errorText: _fieldErrors['email'],
              validator: Validators.newEmail,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Şifre',
              helper: 'En az 8 karakter',
              controller: _password,
              obscure: true,
              enabled: !_busy,
              errorText: _fieldErrors['password'],
              validator: Validators.newPassword,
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
              label: 'Kayıt ol',
              busyLabel: 'Kayıt yapılıyor',
              busy: _busy,
              onPressed: _submit,
            ),
            WakeUpHint(active: _busy),
          ],
        ),
      ),
    ),
  );
}

/// Ekranın düzeni: açıklama, form ve giriş bağlantısı. Sığmazsa kayar.
class _RegisterPage extends StatelessWidget {
  const _RegisterPage({required this.busy, required this.form});

  final bool busy;
  final Widget form;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: const AppTopBar(
        title: 'Kayıt ol',
        showBack: true,
        showBell: false,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  Text(
                    'Hesabın 100.000 ₺ sanal parayla açılır. '
                    'Gerçek para yatırılmaz.',
                    style: text.bodyLarge,
                  ),
                  const SizedBox(height: 16),
                  form,
                  const SizedBox(height: 14),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('Zaten hesabın var mı?', style: text.bodyLarge),
                      TextButton(
                        onPressed: busy
                            ? null
                            : () => Navigator.maybePop(context),
                        child: const Text('Giriş yap'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
