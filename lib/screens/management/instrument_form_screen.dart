// P13 – Varlık ekle ve düzenle ekranı
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/utils/decimal_input.dart';
import 'package:borsalig_mobile/core/utils/symbol_input.dart';
import 'package:borsalig_mobile/core/utils/validators.dart';
import 'package:borsalig_mobile/models/instrument.dart';
import 'package:borsalig_mobile/models/instrument_request.dart';
import 'package:borsalig_mobile/models/market.dart';
import 'package:borsalig_mobile/models/sector.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/instrument_providers.dart';
import 'package:borsalig_mobile/providers/market_providers.dart';
import 'package:borsalig_mobile/screens/trading/quantity_field.dart';
import 'package:borsalig_mobile/widgets/action_bar.dart';
import 'package:borsalig_mobile/widgets/app_text_field.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/confirm_dialog.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/instrument_summary.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/select_menu.dart';
import 'package:borsalig_mobile/widgets/submit_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Varlık ekler veya düzenler (FR-MKT-10, 11). Seçim listelerini okur, hazır
/// olunca [_InstrumentForm]'u açar.
class InstrumentFormScreen extends ConsumerWidget {
  const InstrumentFormScreen({super.key, this.instrument});

  /// Listeden gelen varlık. Null: yeni varlık.
  final Instrument? instrument;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isNew = instrument == null;
    // Düzenlemede piyasa değişmez, listesi de istenmez.
    final markets = isNew ? ref.watch(marketsProvider) : null;
    final sectors = ref.watch(sectorsProvider);
    final all = <AsyncValue<Object>>[?markets, sectors];
    final failed = all
        .where((value) => !value.hasValue && value.hasError && !value.isLoading)
        .firstOrNull;
    return Scaffold(
      appBar: AppTopBar(
        title: isNew ? 'Varlık ekle' : 'Varlık düzenle',
        showBack: true,
        showBell: false,
      ),
      body: failed != null
          ? ErrorView(
              error: failed.error!,
              onRetry: () {
                if (isNew) ref.invalidate(marketsProvider);
                ref.invalidate(sectorsProvider);
              },
            )
          : all.every((value) => value.hasValue)
          ? _InstrumentForm(
              instrument: instrument,
              markets: markets?.requireValue ?? const [],
              sectors: sectors.requireValue,
            )
          : const LoadingView(),
    );
  }
}

/// Formun alanları, ekrandaki sırayla. Adları backend'inkilerle aynıdır.
enum _Field { marketId, sectorId, symbol, name, initialPrice }

class _InstrumentForm extends ConsumerStatefulWidget {
  const _InstrumentForm({
    required this.instrument,
    required this.markets,
    required this.sectors,
  });

  final Instrument? instrument;
  final List<Market> markets;
  final List<Sector> sectors;

  @override
  ConsumerState<_InstrumentForm> createState() => _InstrumentFormState();
}

class _InstrumentFormState extends ConsumerState<_InstrumentForm> {
  final _formKey = GlobalKey<FormState>();
  final _keys = {for (final field in _Field.values) field: GlobalKey()};
  final _symbol = TextEditingController();
  late final _name = TextEditingController(text: widget.instrument?.name);
  final _price = TextEditingController();
  int? _marketId;
  late int? _sectorId = widget.instrument?.sectorId;
  late bool _active = widget.instrument?.active ?? true;
  bool _busy = false;

  /// Seçim alanlarının ve backend'in hataları.
  Map<String, String> _fieldErrors = const {};
  String? _error;

  @override
  void dispose() {
    _symbol.dispose();
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  /// Seçim değişince sadece o alanın hatası kalkar.
  void _select(_Field field, VoidCallback change) => setState(() {
    change();
    _fieldErrors = {..._fieldErrors}..remove(field.name);
  });

  Future<void> _submit() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    final instrument = widget.instrument;
    final isNew = instrument == null;
    _formKey.currentState!.validate();
    final errors = {
      if (isNew && _marketId == null) _Field.marketId: 'Piyasa seç',
      if (_sectorId == null) _Field.sectorId: 'Sektör seç',
      if (isNew) _Field.symbol: ?Validators.instrumentSymbol(_symbol.text),
      _Field.name: ?Validators.instrumentName(_name.text),
      if (isNew) _Field.initialPrice: ?Validators.initialPrice(_price.text),
    };
    setState(() {
      // Metin alanlarının hatasını form kendisi gösterir.
      _fieldErrors = {
        for (final field in [_Field.marketId, _Field.sectorId])
          field.name: ?errors[field],
      };
      _error = null;
    });
    if (errors.isNotEmpty) return _showField(errors.keys.first);
    if (instrument != null && instrument.active && !_active) {
      final confirmed = await showConfirmDialog(
        context,
        title: '${instrument.symbol} pasifleştirilsin mi?',
        message:
            'Bu varlığa emir verilemez. Sonra yeniden aktifleştirebilirsin.',
        confirmLabel: 'Pasifleştir',
      );
      if (!confirmed || !mounted) return;
    }

    // Beklerken ekran kapanabilir, mesaj yine de gösterilir.
    final messages = ref.read(messageProvider.notifier);
    final actions = ref.read(instrumentActionsProvider);
    final name = _name.text.trim();
    setState(() => _busy = true);
    try {
      if (instrument == null) {
        await actions.create(
          InstrumentCreateRequest(
            marketId: _marketId!,
            sectorId: _sectorId!,
            symbol: _symbol.text.trim(),
            name: name,
            initialPrice: parseDecimal(_price.text)!,
          ),
        );
        messages.show('Varlık eklendi');
      } else {
        await actions.update(
          instrument.id,
          InstrumentUpdateRequest(
            name: name,
            sectorId: _sectorId!,
            active: _active,
          ),
        );
        messages.show('Varlık güncellendi');
      }
      if (mounted) context.pop();
    } on ApiException catch (e) {
      if (mounted) _showFailure(e);
    }
  }

  void _showFailure(ApiException e) {
    // 409 tek bir nedenden gelir: sembol kayıtlıdır.
    final errors = e.status == 409
        ? {_Field.symbol.name: e.message}
        : e.fieldErrors;
    final field = _Field.values
        .where((field) => _isVisible(field) && errors.containsKey(field.name))
        .firstOrNull;
    setState(() {
      _busy = false;
      _fieldErrors = errors;
      _error = field != null || e.handledBySession ? null : e.writeMessage;
    });
    if (field != null) _showField(field);
  }

  bool _isVisible(_Field field) =>
      widget.instrument == null ||
      field == _Field.name ||
      field == _Field.sectorId;

  /// Buton altta sabittir: hatalı alan görünmeyen yerde kalabilir.
  void _showField(_Field field) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_keys[field]!.currentContext case final context?) {
          Scrollable.ensureVisible(context);
        }
      });

  @override
  Widget build(BuildContext context) {
    final instrument = widget.instrument;
    final isNew = instrument == null;
    final market = _menu(
      _Field.marketId,
      label: 'Piyasa',
      options: [
        for (final market in widget.markets)
          SelectOption(market.id, market.name),
      ],
      selected: _marketId,
      onChanged: (id) => _marketId = id,
    );
    final sector = _menu(
      _Field.sectorId,
      label: 'Sektör',
      options: [
        for (final sector in widget.sectors)
          SelectOption(sector.id, sector.name),
      ],
      selected: _sectorId,
      onChanged: (id) => _sectorId = id,
    );
    final name = AppTextField(
      key: _keys[_Field.name],
      label: 'Ad',
      controller: _name,
      enabled: !_busy,
      errorText: _fieldErrors[_Field.name.name],
      validator: Validators.instrumentName,
      textCapitalization: TextCapitalization.words,
      textInputAction: isNew ? TextInputAction.next : TextInputAction.done,
    );
    return ActionBarBody(
      actions: ActionBar(
        child: Column(
          children: [
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InfoBox(message: error, tone: InfoTone.red),
              ),
            SubmitButton(
              label: isNew ? 'Varlığı ekle' : 'Kaydet',
              busyLabel: isNew ? 'Varlık ekleniyor' : 'Kaydediliyor',
              busy: _busy,
              onPressed: _submit,
            ),
          ],
        ),
      ),
      children: [
        if (instrument != null) InstrumentSummary(instrument: instrument),
        Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: isNew
                  ? [
                      market,
                      sector,
                      _inset(
                        AppTextField(
                          key: _keys[_Field.symbol],
                          label: 'Sembol',
                          helper: 'Harf ve rakam, en fazla 20 karakter',
                          controller: _symbol,
                          enabled: !_busy,
                          errorText: _fieldErrors[_Field.symbol.name],
                          validator: Validators.instrumentSymbol,
                          inputFormatters: symbolInputFormatters,
                          textCapitalization: TextCapitalization.characters,
                          autocorrect: false,
                        ),
                      ),
                      _inset(name),
                      _inset(
                        AppTextField(
                          key: _keys[_Field.initialPrice],
                          label: 'Başlangıç fiyatı (₺)',
                          helper: 'Sonraki fiyatları simülatör belirler.',
                          controller: _price,
                          enabled: !_busy,
                          errorText: _fieldErrors[_Field.initialPrice.name],
                          validator: Validators.initialPrice,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: decimalInputFormatters,
                          textInputAction: TextInputAction.done,
                        ),
                      ),
                    ]
                  : [_inset(name), sector, _activeSwitch()],
            ),
          ),
        ),
      ],
    );
  }

  /// Seçim alanı kendi yan boşluğunu çizer, metin alanı çizmez.
  Widget _inset(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: child,
  );

  Widget _menu(
    _Field field, {
    required String label,
    required List<SelectOption<int?>> options,
    required int? selected,
    required ValueChanged<int?> onChanged,
  }) {
    final error = _fieldErrors[field.name];
    return Column(
      key: _keys[field],
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SelectMenu<int?>(
          label: label,
          hint: 'Seç',
          framed: true,
          options: options,
          selected: selected,
          enabled: !_busy,
          hasError: error != null,
          onChanged: (id) => _select(field, () => onChanged(id)),
        ),
        if (error != null) _inset(FieldErrorText(error)),
      ],
    );
  }

  Widget _activeSwitch() {
    final theme = Theme.of(context);
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      title: Text('Aktif', style: theme.textTheme.titleSmall),
      subtitle: Text(
        'Pasif varlığa emir verilemez.',
        style: theme.textTheme.bodySmall!.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      value: _active,
      onChanged: _busy ? null : (value) => setState(() => _active = value),
    );
  }
}
