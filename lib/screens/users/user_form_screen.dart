// P11 – Kullanıcı ekle ekranı
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/utils/validators.dart';
import 'package:borsalig_mobile/models/role_name.dart';
import 'package:borsalig_mobile/models/user_create_request.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/user_providers.dart';
import 'package:borsalig_mobile/screens/users/role_options.dart';
import 'package:borsalig_mobile/widgets/action_bar.dart';
import 'package:borsalig_mobile/widgets/app_text_field.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/submit_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Rolü seçilerek yeni hesap açar (FR-USR-03).
class UserFormScreen extends ConsumerStatefulWidget {
  const UserFormScreen({super.key});

  @override
  ConsumerState<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends ConsumerState<UserFormScreen> {
  static const _fields = {'displayName', 'email', 'password'};

  final _formKey = GlobalKey<FormState>();
  final _displayName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  RoleName _role = RoleName.investor;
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
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _fieldErrors = const {};
      _error = null;
    });
    if (!_formKey.currentState!.validate()) return _showFields();
    final messages = ref.read(messageProvider.notifier);
    setState(() => _busy = true);
    try {
      await ref
          .read(userActionsProvider)
          .create(
            UserCreateRequest(
              displayName: _displayName.text.trim(),
              email: _email.text.trim(),
              password: _password.text,
              roleCode: _role.code,
            ),
          );
      messages.show('Kullanıcı oluşturuldu');
      if (mounted) context.pop();
    } on ApiException catch (e) {
      if (mounted) _showError(e);
    }
  }

  void _showError(ApiException e) {
    // 409 tek bir nedenden gelir: e-posta kayıtlıdır.
    final errors = e.status == 409 ? {'email': e.message} : e.fieldErrors;
    final isOnField = errors.keys.any(_fields.contains);
    setState(() {
      _busy = false;
      _fieldErrors = errors;
      _error = isOnField || e.handledBySession ? null : e.writeMessage;
    });
    if (isOnField) _showFields();
  }

  /// Buton altta sabittir: hatalı alan yukarıda, görünmeyen yerde kalabilir.
  void _showFields() => Scrollable.ensureVisible(_formKey.currentContext!);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const AppTopBar(
      title: 'Kullanıcı ekle',
      showBack: true,
      showBell: false,
    ),
    body: ActionBarBody(
      actions: ActionBar(
        child: Column(
          children: [
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InfoBox(message: error, tone: InfoTone.red),
              ),
            SubmitButton(
              label: 'Kullanıcıyı ekle',
              busyLabel: 'Kullanıcı ekleniyor',
              busy: _busy,
              onPressed: _submit,
            ),
          ],
        ),
      ),
      children: [
        Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            child: Column(
              children: [
                // Otomatik doldurma ipucu verilmez: telefon, Admin'in kendi
                // bilgilerini başkasının hesabına önerirdi.
                AppTextField(
                  label: 'Görünen ad',
                  controller: _displayName,
                  enabled: !_busy,
                  errorText: _fieldErrors['displayName'],
                  validator: Validators.displayName,
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'E-posta',
                  controller: _email,
                  enabled: !_busy,
                  errorText: _fieldErrors['email'],
                  validator: Validators.newEmail,
                  keyboardType: TextInputType.emailAddress,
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
                ),
              ],
            ),
          ),
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
          child: Semantics(
            header: true,
            child: Text('Rol', style: Theme.of(context).textTheme.titleSmall),
          ),
        ),
        RoleOptions(
          selected: _role,
          onChanged: _busy ? null : (role) => setState(() => _role = role),
        ),
        const SizedBox(height: 12),
      ],
    ),
  );
}
