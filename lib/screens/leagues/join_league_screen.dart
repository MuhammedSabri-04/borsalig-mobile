// P07 – Koduyla katıl ekranı, P09 – zil yok
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/core/utils/validators.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/league_providers.dart';
import 'package:borsalig_mobile/screens/leagues/league_dialogs.dart';
import 'package:borsalig_mobile/widgets/app_text_field.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/submit_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Davet koduyla lige katılma (FR-LGE-03…06).
class JoinLeagueScreen extends ConsumerStatefulWidget {
  const JoinLeagueScreen({super.key});

  @override
  ConsumerState<JoinLeagueScreen> createState() => _JoinLeagueScreenState();
}

class _JoinLeagueScreenState extends ConsumerState<JoinLeagueScreen> {
  /// Kodla ilgili hatalar: kod yok, zaten üye, lig başlamış.
  static const _codeStatuses = {404, 409, 422};

  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  bool _busy = false;
  String? _codeError;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    final messages = ref.read(messageProvider.notifier);
    setState(() {
      _busy = true;
      _codeError = null;
      _error = null;
    });
    try {
      final leagueId = await ref
          .read(leagueActionsProvider)
          .join(_code.text.trim());
      messages.show('Lige katıldın');
      // `go`: geri tuşu bu forma değil Ligler'e döner.
      if (mounted) context.go(Routes.league(leagueId));
    } on ApiException catch (e) {
      if (mounted && !e.handledBySession) setState(() => _showError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showError(ApiException e) {
    if (e.isNetwork) {
      _error = noAnswerMessage;
    } else if (_codeStatuses.contains(e.status)) {
      _codeError = e.message;
    } else {
      _codeError = e.fieldErrors['inviteCode'];
      _error = _codeError == null ? e.message : null;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const AppTopBar(
      title: 'Koduyla katıl',
      showBack: true,
      showBell: false,
    ),
    body: SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Ligi kuran kişiden aldığın 8 karakterlik kodu yaz.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Davet kodu',
                    controller: _code,
                    enabled: !_busy,
                    autocorrect: false,
                    errorText: _codeError,
                    validator: Validators.inviteCode,
                    textInputAction: TextInputAction.done,
                    onSubmitted: _submit,
                  ),
                  const SizedBox(height: 14),
                  if (_error case final error?) ...[
                    InfoBox(message: error, tone: InfoTone.red),
                    const SizedBox(height: 14),
                  ],
                  SubmitButton(
                    label: 'Lige katıl',
                    busyLabel: 'Lige katılınıyor',
                    busy: _busy,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
