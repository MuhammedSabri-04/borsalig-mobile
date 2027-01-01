// P13 – Piyasa yönetimi: simülatör ve piyasa olayı
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/utils/decimal_input.dart';
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/core/utils/validators.dart';
import 'package:borsalig_mobile/models/market_event.dart';
import 'package:borsalig_mobile/models/simulator_status.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/market_providers.dart';
import 'package:borsalig_mobile/providers/simulator_providers.dart';
import 'package:borsalig_mobile/screens/trading/quantity_field.dart';
import 'package:borsalig_mobile/widgets/action_bar.dart';
import 'package:borsalig_mobile/widgets/app_tabs.dart';
import 'package:borsalig_mobile/widgets/app_text_field.dart';
import 'package:borsalig_mobile/widgets/confirm_dialog.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/permission_gate.dart';
import 'package:borsalig_mobile/widgets/select_menu.dart';
import 'package:borsalig_mobile/widgets/submit_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Simülatörün durumu ve olay formu (FR-SIM-08…10).
class MarketEventTab extends ConsumerStatefulWidget {
  const MarketEventTab({super.key});

  @override
  ConsumerState<MarketEventTab> createState() => _MarketEventTabState();
}

class _MarketEventTabState extends ConsumerState<MarketEventTab> {
  static const _fields = {'targetId', 'percent'};

  final _formKey = GlobalKey<FormState>();
  final _targetKey = GlobalKey();
  final _percent = TextEditingController();
  MarketEventTarget _target = MarketEventTarget.market;
  int? _targetId;
  bool _isRise = true;
  bool _busy = false;
  Map<String, String> _fieldErrors = const {};
  String? _error;

  @override
  void dispose() {
    _percent.dispose();
    super.dispose();
  }

  void _change(VoidCallback change) => setState(() {
    change();
    _fieldErrors = const {};
    _error = null;
  });

  /// Buton altta sabittir: hatalı alan görünmeyen yerde kalabilir.
  void _show(GlobalKey key) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (key.currentContext case final context?) {
          Scrollable.ensureVisible(context);
        }
      });

  /// [target]: seçili hedefin seçeneği. Hedef listeden kalktıysa da null'dır.
  Future<void> _submit(SelectOption<int?>? target) async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    final isPercentValid = _formKey.currentState!.validate();
    _change(() {});
    if (target == null) {
      setState(() => _fieldErrors = {'targetId': '${_target.label} seç'});
    }
    if (target == null) return _show(_targetKey);
    if (!isPercentValid) return _show(_formKey);

    final typed = parseDecimal(_percent.text)!;
    final percent = _isRise ? typed : -typed;
    final place = switch (_target) {
      .market => '${target.label} piyasasındaki',
      .sector => '${target.label} sektöründeki',
    };
    final confirmed = await showConfirmDialog(
      context,
      title: 'Olay uygulansın mı?',
      message:
          '$place bütün varlıkların fiyatı '
          '${Formatters.percentChange(percent)} değişecek.',
      confirmLabel: 'Uygula',
    );
    if (!confirmed || !mounted) return;
    // Beklerken sekme kapanabilir, mesaj yine de gösterilir.
    final messages = ref.read(messageProvider.notifier);
    final simulator = ref.read(simulatorProvider.notifier);
    setState(() => _busy = true);
    try {
      final affected = await simulator.triggerEvent(
        MarketEventRequest(
          target: _target,
          targetId: target.value!,
          percent: percent,
        ),
      );
      messages.show(
        affected == 0
            ? 'Hedefte aktif varlık yok, fiyat değişmedi'
            : 'Piyasa olayı uygulandı, $affected varlığın fiyatı değişti',
      );
      // Hedef kalır: aynı yere ikinci olay kolayca uygulanır.
      if (mounted) _percent.clear();
    } on ApiException catch (e) {
      if (mounted) {
        final isOnField = e.fieldErrors.keys.any(_fields.contains);
        setState(() {
          _fieldErrors = e.fieldErrors;
          _error = isOnField || e.handledBySession ? null : e.writeMessage;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final markets = ref.watch(marketsProvider);
    final sectors = ref.watch(sectorsProvider);
    final AsyncValue<Object> source = switch (_target) {
      .market => markets,
      .sector => sectors,
    };
    final options = switch (_target) {
      .market => [
        for (final market in markets.value ?? const [])
          SelectOption<int?>(market.id, market.name),
      ],
      .sector => [
        for (final sector in sectors.value ?? const [])
          SelectOption<int?>(sector.id, sector.name),
      ],
    };
    final selected = options
        .where((option) => option.value == _targetId)
        .firstOrNull;
    final targetError = _fieldErrors['targetId'];
    final isUnread = !source.hasValue && source.hasError && !source.isLoading;
    return ActionBarBody(
      actions: ActionBar(
        child: Column(
          children: [
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InfoBox(message: error, tone: InfoTone.red),
              ),
            PermissionGate(
              permission: Permissions.marketEventTrigger,
              child: SubmitButton(
                label: 'Uygula',
                busyLabel: 'Uygulanıyor',
                busy: _busy,
                onPressed: () => _submit(selected),
              ),
            ),
          ],
        ),
      ),
      children: [
        const _SimulatorRow(),
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
          child: Semantics(
            header: true,
            child: Text(
              'Piyasa olayı uygula',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        AppTabs(
          labels: [for (final target in MarketEventTarget.values) target.label],
          selected: _target.index,
          onChanged: (index) {
            final target = MarketEventTarget.values[index];
            if (_busy || target == _target) return;
            _change(() {
              _target = target;
              _targetId = null;
            });
          },
        ),
        const Divider(),
        const SizedBox(height: 14),
        if (isUnread)
          _Unread(
            error: source.error!,
            onRetry: () => ref.invalidate(switch (_target) {
              .market => marketsProvider,
              .sector => sectorsProvider,
            }),
          )
        else
          SelectMenu<int?>(
            key: _targetKey,
            label: _target.label,
            hint: source.hasValue ? 'Seç' : 'Yükleniyor',
            framed: true,
            options: options,
            selected: _targetId,
            enabled: !_busy && source.hasValue,
            hasError: targetError != null,
            onChanged: (id) => _change(() => _targetId = id),
          ),
        if (targetError != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: FieldErrorText(targetError),
          ),
        const SizedBox(height: 8),
        AppTabs(
          labels: const ['Artış', 'Düşüş'],
          selected: _isRise ? 0 : 1,
          onChanged: (index) {
            if (!_busy) _change(() => _isRise = index == 0);
          },
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
          child: Form(
            key: _formKey,
            child: AppTextField(
              label: 'Yüzde değişim',
              helper: 'En fazla 50. Virgülden sonra en fazla 2 hane.',
              controller: _percent,
              enabled: !_busy,
              errorText: _fieldErrors['percent'],
              validator: Validators.eventPercent,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: decimalInputFormatters,
              textInputAction: TextInputAction.done,
            ),
          ),
        ),
      ],
    );
  }
}

/// Simülatör çalışıyor mu, yanında tek buton. Onay yoktur: hemen geri alınır.
class _SimulatorRow extends ConsumerStatefulWidget {
  const _SimulatorRow();

  @override
  ConsumerState<_SimulatorRow> createState() => _SimulatorRowState();
}

class _SimulatorRowState extends ConsumerState<_SimulatorRow> {
  bool _busy = false;

  Future<void> _toggle(SimulatorStatus status) async {
    if (_busy) return;
    final messages = ref.read(messageProvider.notifier);
    final simulator = ref.read(simulatorProvider.notifier);
    setState(() => _busy = true);
    try {
      await (status.isRunning ? simulator.pause() : simulator.resume());
    } on ApiException catch (e) {
      if (!e.handledBySession) messages.show(e.writeMessage);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(simulatorProvider);
    final styles = Theme.of(context).textTheme;
    return status.when(
      // "Tekrar dene"den sonra eski hata değil "Yükleniyor" görünür.
      skipLoadingOnRefresh: status.hasValue,
      loading: () => const _StatusLine(child: Text('Yükleniyor')),
      error: (error, _) => _Unread(
        error: error,
        onRetry: () => ref.invalidate(simulatorProvider),
      ),
      data: (status) => _StatusLine(
        action: PermissionGate(
          permission: Permissions.marketEventTrigger,
          child: OutlinedButton(
            onPressed: _busy ? null : () => _toggle(status),
            child: Text(status.isRunning ? 'Durdur' : 'Başlat'),
          ),
        ),
        child: Semantics(
          liveRegion: true,
          child: Text(
            status.isRunning
                ? 'Simülatör çalışıyor '
                      "(${status.intervalSeconds} sn'de bir)"
                : 'Simülatör durduruldu',
            style: styles.titleSmall,
          ),
        ),
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.child, this.action});

  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 76),
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    child: Row(
      children: [
        Expanded(child: child),
        if (action case final action?) ...[const SizedBox(width: 12), action],
      ],
    ),
  );
}

/// Okunamayan verinin yerinde mesajı ve "Tekrar dene".
class _Unread extends StatelessWidget {
  const _Unread({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => _StatusLine(
    action: TextButton(onPressed: onRetry, child: const Text('Tekrar dene')),
    child: Semantics(
      liveRegion: true,
      child: Text(switch (error) {
        ApiException(:final message) => message,
        _ => 'Beklenmeyen bir hata oluştu',
      }),
    ),
  );
}
