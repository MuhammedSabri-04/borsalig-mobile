// P04 – Giriş ekranı, P10 – geçişin başladığı çubuk
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/core/utils/validators.dart';
import 'package:borsalig_mobile/models/login_request.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/providers/welcome_provider.dart';
import 'package:borsalig_mobile/widgets/app_text_field.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/rank_bars_header.dart';
import 'package:borsalig_mobile/widgets/submit_button.dart';
import 'package:borsalig_mobile/widgets/wake_up_hint.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  Map<String, String> _fieldErrors = const {};
  String? _error;

  @override
  void dispose() {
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
      // Başarıda sayfa açılmaz: oturum açılınca router Ana sayfa'ya götürür.
      await ref
          .read(authProvider.notifier)
          .login(
            LoginRequest(email: _email.text.trim(), password: _password.text),
          );
    } on ApiException catch (e) {
      if (mounted) _showError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showError(ApiException e) => setState(() {
    _fieldErrors = e.fieldErrors;
    final hasField =
        e.fieldErrors.containsKey('email') ||
        e.fieldErrors.containsKey('password');
    _error = hasField ? null : e.message;
    if (e.status == 401) _password.clear();
  });

  @override
  Widget build(BuildContext context) => _LoginPage(
    busy: _busy,
    form: AutofillGroup(
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            AppTextField(
              label: 'E-posta',
              controller: _email,
              enabled: !_busy,
              errorText: _fieldErrors['email'],
              validator: Validators.loginEmail,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Şifre',
              controller: _password,
              obscure: true,
              enabled: !_busy,
              errorText: _fieldErrors['password'],
              validator: Validators.loginPassword,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onSubmitted: _submit,
            ),
            const SizedBox(height: 14),
            if (_error case final error?) ...[
              InfoBox(message: error, tone: InfoTone.red),
              const SizedBox(height: 14),
            ],
            SubmitButton(
              label: 'Giriş yap',
              busyLabel: 'Giriş yapılıyor',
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

/// Ekranın düzeni: üstte bant, altında form, en altta kayıt bağlantısı.
/// Klavye açılınca veya ekran kısaysa bütün sayfa kayar.
class _LoginPage extends ConsumerWidget {
  const _LoginPage({required this.busy, required this.form});

  final bool busy;
  final Widget form;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: RankBarsHeader(
            busy: busy,
            compact: MediaQuery.sizeOf(context).height < 480,
            userBarKey: ref.watch(welcomeAnchorsProvider).loginBar,
          ),
        ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: SafeArea(
            top: false,
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 22, 28, 12),
                  child: Column(
                    children: [
                      form,
                      const Spacer(),
                      _RegisterLink(busy: busy),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _RegisterLink extends StatelessWidget {
  const _RegisterLink({required this.busy});

  final bool busy;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('Hesabın yok mu?', style: Theme.of(context).textTheme.bodyLarge),
        TextButton(
          onPressed: busy ? null : () => context.push(Routes.register),
          child: const Text('Kayıt ol'),
        ),
      ],
    ),
  );
}
