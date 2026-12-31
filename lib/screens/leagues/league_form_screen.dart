// P07 – Lig oluştur / düzenle ekranı, P09 – zil yok
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/core/utils/decimal_input.dart';
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/core/utils/validators.dart';
import 'package:borsalig_mobile/models/league.dart';
import 'package:borsalig_mobile/models/league_request.dart';
import 'package:borsalig_mobile/models/market.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/league_providers.dart';
import 'package:borsalig_mobile/providers/market_providers.dart';
import 'package:borsalig_mobile/screens/leagues/date_time_field.dart';
import 'package:borsalig_mobile/screens/leagues/league_dialogs.dart';
import 'package:borsalig_mobile/screens/trading/quantity_field.dart';
import 'package:borsalig_mobile/widgets/app_text_field.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/league_members_section.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/status_badge.dart';
import 'package:borsalig_mobile/widgets/submit_button.dart';
import 'package:borsalig_mobile/widgets/symbol_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Lig kurma ve düzenleme (FR-LGE-01, 02, 07). Formun ihtiyacı olan veriyi
/// okur, hazır olunca [_LeagueForm]'u açar.
class LeagueFormScreen extends ConsumerWidget {
  const LeagueFormScreen({super.key, this.leagueId});

  /// Null: yeni lig.
  final int? leagueId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leagueId = this.leagueId;
    final markets = ref.watch(marketsProvider);
    final detail = leagueId == null
        ? null
        : ref.watch(leagueDetailProvider(leagueId));
    final all = <AsyncValue<Object>>[markets, ?detail];
    final failed = all
        .where((value) => !value.hasValue && value.hasError && !value.isLoading)
        .firstOrNull;
    return Scaffold(
      appBar: AppTopBar(
        title: leagueId == null ? 'Lig oluştur' : 'Ligi düzenle',
        showBack: true,
        showBell: false,
      ),
      body: failed != null
          ? ErrorView(
              error: failed.error!,
              onRetry: () {
                ref.invalidate(marketsProvider);
                if (leagueId != null) {
                  ref.invalidate(leagueDetailProvider(leagueId));
                }
              },
            )
          : all.every((value) => value.hasValue)
          ? _LeagueForm(
              league: detail?.requireValue.league,
              markets: markets.requireValue,
            )
          : const LoadingView(),
    );
  }
}

class _LeagueForm extends ConsumerStatefulWidget {
  const _LeagueForm({required this.league, required this.markets});

  /// Düzenlenen lig. Üye çıkarılınca yeniden okunur, form açık kalır.
  final League? league;
  final List<Market> markets;

  @override
  ConsumerState<_LeagueForm> createState() => _LeagueFormState();
}

class _LeagueFormState extends ConsumerState<_LeagueForm> {
  static const _fields = {
    'name',
    'startingBalance',
    'startAt',
    'endAt',
    'marketCodes',
  };

  final _formKey = GlobalKey<FormState>();
  final _errorKey = GlobalKey();
  final _name = TextEditingController();
  final _balance = TextEditingController();
  DateTime? _startAt;
  DateTime? _endAt;
  final _marketCodes = <String>{};
  bool _busy = false;
  bool _removing = false;

  /// Backend'in alan adlarıyla.
  Map<String, String> _fieldErrors = const {};
  String? _error;

  @override
  void initState() {
    super.initState();
    // Alanlar bir kez doldurulur. Lig yeniden okununca yazılan değişmez.
    final league = widget.league;
    if (league == null) return;
    _name.text = league.name;
    _balance.text = Formatters.money(league.startingBalance);
    _startAt = league.startAt;
    _endAt = league.endAt;
    _marketCodes.addAll([for (final market in league.markets) market.code]);
  }

  @override
  void dispose() {
    _name.dispose();
    _balance.dispose();
    super.dispose();
  }

  /// Aktif piyasalar ve ligde zaten olanlar. Ligde olmayan pasif piyasa
  /// sunulmaz (FR-LGE-07).
  List<_MarketOption> get _options {
    final ofLeague = widget.league?.markets ?? const <LeagueMarket>[];
    final leagueCodes = {for (final market in ofLeague) market.code};
    final knownCodes = {for (final market in widget.markets) market.code};
    return [
      for (final market in widget.markets)
        if (market.active || leagueCodes.contains(market.code))
          (code: market.code, name: market.name, isActive: market.active),
      // Pasif piyasa Yatırımcının piyasa listesinde hiç gelmez.
      for (final market in ofLeague)
        if (!knownCodes.contains(market.code))
          (code: market.code, name: market.name, isActive: false),
    ];
  }

  /// Seçilen değer değişince eski hatalar kalkar.
  void _change(VoidCallback change) => setState(() {
    change();
    _fieldErrors = const {};
    _error = null;
  });

  /// Metin alanları dışındaki kurallar. Şimdiki zamana bakılmaz, geçmişteki
  /// başlangıcı backend reddeder (M27).
  Map<String, String> _validate(List<String> marketCodes) {
    final startAt = _startAt;
    final endAt = _endAt;
    return {
      if (startAt == null) 'startAt': 'Başlangıç zamanı seç',
      if (endAt == null)
        'endAt': 'Bitiş zamanı seç'
      else if (startAt != null && !endAt.isAfter(startAt))
        'endAt': 'Bitiş zamanı başlangıçtan sonra olmalı'
      else if (startAt != null &&
          endAt.isAfter(startAt.copyWith(year: startAt.year + 1)))
        'endAt': 'Lig en fazla bir yıl sürebilir',
      if (marketCodes.isEmpty) 'marketCodes': 'En az bir piyasa seç',
    };
  }

  Future<void> _submit() async {
    if (_busy || _removing) return;
    FocusScope.of(context).unfocus();
    final marketCodes = [
      for (final option in _options)
        if (_marketCodes.contains(option.code)) option.code,
    ];
    final areTextsValid = _formKey.currentState!.validate();
    final errors = _validate(marketCodes);
    final isValid = areTextsValid && errors.isEmpty;
    setState(() {
      _fieldErrors = errors;
      _error = null;
      _busy = isValid;
    });
    if (!isValid) {
      if (!areTextsValid) _showFirstField();
      return;
    }

    final league = widget.league;
    final actions = ref.read(leagueActionsProvider);
    final messages = ref.read(messageProvider.notifier);
    final request = LeagueRequest(
      name: _name.text.trim(),
      startingBalance: league == null ? parseDecimal(_balance.text) : null,
      startAt: _startAt!,
      endAt: _endAt!,
      marketCodes: marketCodes,
    );
    try {
      if (league == null) {
        final id = await actions.create(request);
        messages.show('Lig oluşturuldu');
        // `go`: geri tuşu bu forma değil Ligler'e döner.
        if (mounted) context.go(Routes.league(id));
      } else {
        await actions.update(league.id, request);
        messages.show('Lig güncellendi');
        if (!mounted) return;
        context.canPop() ? context.pop() : context.go(Routes.league(league.id));
      }
    } on ApiException catch (e) {
      if (mounted && !e.handledBySession) _showFailure(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showFailure(ApiException e) {
    setState(() => _fieldErrors = e.fieldErrors);
    if (!e.fieldErrors.keys.any(_fields.contains)) {
      _showError(
        e.isNetwork && widget.league == null ? noAnswerMessage : e.message,
      );
    } else if (e.fieldErrors.containsKey('name') ||
        e.fieldErrors.containsKey('startingBalance')) {
      _showFirstField();
    }
  }

  /// Mesaj butonun üstündedir. Üye listesi uzunsa ekranın dışında kalabilir,
  /// bu yüzden ona kaydırılır.
  void _showError(String message) {
    setState(() => _error = message);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_errorKey.currentContext case final box?) {
        Scrollable.ensureVisible(box, alignment: 0.5);
      }
    });
  }

  /// Küçük ekranda hatalı ad veya bakiye yukarıda, görünmeden kalırdı.
  void _showFirstField() => Scrollable.ensureVisible(_formKey.currentContext!);

  void _setRemoving(bool removing) {
    if (mounted) setState(() => _removing = removing);
  }

  void _remove(League league, LeagueMember member) {
    setState(() => _error = null);
    confirmRemoveMember(
      context,
      ref,
      league: league,
      member: member,
      onBusy: _setRemoving,
      onError: (message) {
        if (mounted) _showError(message);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final league = widget.league;
    final styles = Theme.of(context).textTheme;
    return SafeArea(
      top: false,
      // `ListView` değil: ekran dışında kalan alan bellekten silinmez.
      child: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppTextField(
                          label: 'Lig adı',
                          controller: _name,
                          enabled: !_busy,
                          errorText: _fieldErrors['name'],
                          validator: Validators.leagueName,
                          textCapitalization: TextCapitalization.words,
                        ),
                        const SizedBox(height: 14),
                        if (league == null)
                          AppTextField(
                            label: 'Başlangıç bakiyesi',
                            controller: _balance,
                            enabled: !_busy,
                            errorText: _fieldErrors['startingBalance'],
                            validator: Validators.startingBalance,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: decimalInputFormatters,
                            textInputAction: TextInputAction.done,
                          )
                        else
                          AppTextField(
                            label: 'Başlangıç bakiyesi',
                            controller: _balance,
                            enabled: false,
                            suffixText: 'Değiştirilemez',
                          ),
                        const SizedBox(height: 14),
                        DateTimeField(
                          label: 'Başlangıç',
                          value: _startAt,
                          enabled: !_busy,
                          errorText: _fieldErrors['startAt'],
                          onChanged: (value) => _change(() => _startAt = value),
                        ),
                        const SizedBox(height: 14),
                        DateTimeField(
                          label: 'Bitiş',
                          value: _endAt,
                          enabled: !_busy,
                          errorText: _fieldErrors['endAt'],
                          onChanged: (value) => _change(() => _endAt = value),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Saatler İstanbul saatidir',
                          style: styles.bodySmall!.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'İzinli piyasalar',
                          style: styles.bodyMedium!.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        for (final option in _options)
                          _MarketTile(
                            option: option,
                            isSelected: _marketCodes.contains(option.code),
                            onChanged: _busy
                                ? null
                                : (isSelected) => _change(
                                    () => isSelected
                                        ? _marketCodes.add(option.code)
                                        : _marketCodes.remove(option.code),
                                  ),
                          ),
                        if (_fieldErrors['marketCodes'] case final error?)
                          FieldErrorText(error),
                        const SizedBox(height: 20),
                        if (_error case final error?) ...[
                          InfoBox(
                            key: _errorKey,
                            message: error,
                            tone: InfoTone.red,
                          ),
                          const SizedBox(height: 14),
                        ],
                        SubmitButton(
                          label: league == null ? 'Lig oluştur' : 'Kaydet',
                          busyLabel: league == null
                              ? 'Lig oluşturuluyor'
                              : 'Kaydediliyor',
                          busy: _busy,
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  ),
                ),
                if (league != null)
                  LeagueMembersSection(
                    league: league,
                    onRemove: _busy || _removing
                        ? null
                        : (member) => _remove(league, member),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

typedef _MarketOption = ({String code, String name, bool isActive});

class _MarketTile extends StatelessWidget {
  const _MarketTile({
    required this.option,
    required this.isSelected,
    required this.onChanged,
  });

  final _MarketOption option;
  final bool isSelected;

  /// İstek sürerken null, kutu kilitlenir.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      value: isSelected,
      onChanged: onChanged == null ? null : (value) => onChanged(value!),
      title: SymbolLine(symbol: option.code, text: option.name),
      secondary: option.isActive
          ? null
          : const StatusBadge(label: 'Pasif', tone: .gray),
    );
  }
}
