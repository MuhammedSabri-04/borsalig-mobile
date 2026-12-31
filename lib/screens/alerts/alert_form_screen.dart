// P08 – Alarm kur ekranı, P09 – zil yok
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/utils/decimal_input.dart';
import 'package:borsalig_mobile/core/utils/validators.dart';
import 'package:borsalig_mobile/models/alert_request.dart';
import 'package:borsalig_mobile/models/instrument.dart';
import 'package:borsalig_mobile/models/price_alert.dart';
import 'package:borsalig_mobile/providers/alert_providers.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/instrument_providers.dart';
import 'package:borsalig_mobile/providers/market_providers.dart';
import 'package:borsalig_mobile/widgets/action_bar.dart';
import 'package:borsalig_mobile/widgets/app_tabs.dart';
import 'package:borsalig_mobile/widgets/app_text_field.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/instrument_summary.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/submit_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Varlığa fiyat alarmı kurar (FR-ALR-01, 05).
class AlertFormScreen extends ConsumerWidget {
  const AlertFormScreen({super.key, required this.instrumentId});

  final int instrumentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final instrument = ref.watch(instrumentProvider(instrumentId));
    // Sadece not içindir: okunamazsa form yine açılır.
    final markets = ref.watch(marketsProvider).value ?? const [];
    return Scaffold(
      appBar: const AppTopBar(
        title: 'Alarm kur',
        showBack: true,
        showBell: false,
      ),
      body: instrument.when(
        // Fiyat yenilenirken veya yenileme hata alınca form ekranda kalır.
        skipLoadingOnReload: true,
        skipLoadingOnRefresh: instrument.hasValue,
        skipError: true,
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(
          error: error,
          onRetry: () => ref.invalidate(instrumentProvider(instrumentId)),
        ),
        data: (instrument) => _AlertForm(
          instrument: instrument,
          isMarketClosed: markets.any(
            (market) => market.code == instrument.marketCode && !market.isOpen,
          ),
        ),
      ),
    );
  }
}

class _AlertForm extends ConsumerStatefulWidget {
  const _AlertForm({required this.instrument, required this.isMarketClosed});

  final Instrument instrument;
  final bool isMarketClosed;

  @override
  ConsumerState<_AlertForm> createState() => _AlertFormState();
}

class _AlertFormState extends ConsumerState<_AlertForm> {
  final _formKey = GlobalKey<FormState>();
  final _target = TextEditingController();
  AlertCondition _condition = AlertCondition.above;
  bool _busy = false;
  ApiException? _failure;

  @override
  void dispose() {
    _target.dispose();
    super.dispose();
  }

  /// Hedef güncel fiyatla karşılaştırılmaz, kararı backend verir (FR-ALR-05).
  Future<void> _submit() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() => _failure = null);
    if (!_formKey.currentState!.validate()) return;
    final messages = ref.read(messageProvider.notifier);
    final actions = ref.read(alertActionsProvider);
    setState(() => _busy = true);
    try {
      await actions.create(
        AlertRequest(
          instrumentId: widget.instrument.id,
          condition: _condition,
          targetPrice: parseDecimal(_target.text)!,
        ),
      );
      messages.show('Alarm kuruldu');
      if (mounted) context.pop();
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _failure = e.handledBySession ? null : e;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final fieldError = _failure?.fieldErrors['targetPrice'];
    final error = fieldError == null ? _failure?.writeMessage : null;
    return ActionBarBody(
      actions: ActionBar(
        child: Column(
          children: [
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InfoBox(message: error, tone: InfoTone.red),
              ),
            SubmitButton(
              label: 'Alarm kur',
              busyLabel: 'Alarm kuruluyor',
              busy: _busy,
              onPressed: _submit,
            ),
          ],
        ),
      ),
      children: [
        InstrumentSummary(instrument: widget.instrument),
        AppTabs(
          labels: [for (final value in AlertCondition.values) value.label],
          selected: _condition.index,
          onChanged: (index) {
            if (_busy) return;
            setState(() {
              _condition = AlertCondition.values[index];
              _failure = null;
            });
          },
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Form(
                key: _formKey,
                child: AppTextField(
                  label: 'Hedef fiyat',
                  controller: _target,
                  enabled: !_busy,
                  errorText: fieldError,
                  validator: Validators.targetPrice,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: decimalInputFormatters,
                  textInputAction: TextInputAction.done,
                  onSubmitted: _submit,
                ),
              ),
              const SizedBox(height: 20),
              const InfoBox(
                message: 'Alarm, fiyat bir sonraki değiştiğinde denetlenir.',
                tone: InfoTone.gray,
              ),
              if (widget.isMarketClosed) ...[
                const SizedBox(height: 12),
                const InfoBox(
                  message: 'Piyasa kapalı, alarm genelde açılışı bekler.',
                  tone: InfoTone.yellow,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
