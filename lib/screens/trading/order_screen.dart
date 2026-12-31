// P06 – Emir ver ekranı, P09 – zil yok
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/models/instrument.dart';
import 'package:borsalig_mobile/models/market.dart';
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/models/order_request.dart';
import 'package:borsalig_mobile/models/portfolio.dart';
import 'package:borsalig_mobile/models/portfolio_summary.dart';
import 'package:borsalig_mobile/providers/instrument_providers.dart';
import 'package:borsalig_mobile/providers/market_providers.dart';
import 'package:borsalig_mobile/providers/order_providers.dart';
import 'package:borsalig_mobile/providers/permission_providers.dart';
import 'package:borsalig_mobile/providers/portfolio_providers.dart';
import 'package:borsalig_mobile/providers/settings_providers.dart';
import 'package:borsalig_mobile/screens/trading/order_result_screen.dart';
import 'package:borsalig_mobile/screens/trading/quantity_field.dart';
import 'package:borsalig_mobile/widgets/action_bar.dart';
import 'package:borsalig_mobile/widgets/app_tabs.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/empty_state.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/portfolio_picker.dart';
import 'package:borsalig_mobile/widgets/submit_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Piyasa emri verme (FR-TRD-01…15). Formun ihtiyacı olan varlık, piyasa ve
/// portföyleri okur, hazır olunca [_OrderForm]'u açar.
class OrderScreen extends ConsumerWidget {
  const OrderScreen({
    super.key,
    required this.instrumentId,
    required this.side,
  });

  final int instrumentId;

  /// Açılışta seçili yön.
  final OrderSide side;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Yetki yoksa portföy provider'larına hiç dokunulmaz, istek atılmaz.
    final canReadPortfolios = ref
        .watch(permissionsProvider)
        .contains(Permissions.portfolioRead);
    final instrument = ref.watch(instrumentProvider(instrumentId));
    final markets = ref.watch(marketsProvider);
    final portfolios = canReadPortfolios
        ? ref.watch(portfoliosProvider)
        : const AsyncData(<PortfolioSummary>[]);
    final isDeveloper = ref.watch(developerModeProvider);

    final all = <AsyncValue<Object>>[instrument, markets, portfolios];
    final failed = all
        .where((value) => !value.hasValue && value.hasError && !value.isLoading)
        .firstOrNull;
    final isReady = all.every((value) => value.hasValue);
    return Scaffold(
      appBar: AppTopBar(
        title: switch (instrument.value) {
          final value? => '${value.symbol} emri',
          null => 'Emir ver',
        },
        showBack: true,
        showBell: false,
      ),
      body: failed != null
          ? ErrorView(
              error: failed.error!,
              onRetry: () => ref
                ..invalidate(instrumentProvider(instrumentId))
                ..invalidate(marketsProvider)
                ..invalidate(portfoliosProvider),
            )
          : !isReady
          ? const LoadingView()
          : _body(
              instrument: instrument.requireValue,
              markets: markets.requireValue,
              tradable: [
                for (final item in portfolios.requireValue)
                  if (item.canTrade) item,
              ],
              canReadPortfolios: canReadPortfolios,
              isDeveloper: isDeveloper,
            ),
    );
  }

  Widget _body({
    required Instrument instrument,
    required List<Market> markets,
    required List<PortfolioSummary> tradable,
    required bool canReadPortfolios,
    required bool isDeveloper,
  }) {
    if (!instrument.active) {
      return EmptyState(title: 'Emir verilemez', message: 'Bu varlık pasif.');
    }
    // Portföylerini okuyamayan biri formu sadece geliştirici modunda görür:
    // isteği gönderip backend'in 403'ünü denemek için (M11).
    if (tradable.isEmpty && (canReadPortfolios || !isDeveloper)) {
      return EmptyState(
        title: 'Emir verilemez',
        message: 'Emir verebileceğin bir portföyün yok.',
      );
    }
    return _OrderForm(
      instrument: instrument,
      market: markets
          .where((market) => market.code == instrument.marketCode)
          .firstOrNull,
      portfolios: tradable,
      canReadPortfolios: canReadPortfolios,
      side: side,
    );
  }
}

class _OrderForm extends ConsumerStatefulWidget {
  const _OrderForm({
    required this.instrument,
    required this.market,
    required this.portfolios,
    required this.canReadPortfolios,
    required this.side,
  });

  /// Fiyatı form açıkken yenilenir.
  final Instrument instrument;

  /// Pasif piyasa listede gelmez.
  final Market? market;

  /// Sadece emir verilebilen portföyler.
  final List<PortfolioSummary> portfolios;
  final bool canReadPortfolios;
  final OrderSide side;

  @override
  ConsumerState<_OrderForm> createState() => _OrderFormState();
}

class _OrderFormState extends ConsumerState<_OrderForm> {
  final _quantity = TextEditingController(text: '1');
  late OrderSide _side = widget.side;
  int? _portfolioId;
  bool _busy = false;

  /// Backend'in alan adlarıyla: `quantity`, `portfolioId`.
  Map<String, String> _fieldErrors = const {};
  ApiException? _failure;

  @override
  void initState() {
    super.initState();
    final selectedId = ref.read(selectedPortfolioIdProvider);
    final portfolios = widget.portfolios;
    final initial =
        portfolios.where((item) => item.id == selectedId).firstOrNull ??
        portfolios.where((item) => item.isPersonal).firstOrNull;
    _portfolioId = initial?.id;
  }

  @override
  void didUpdateWidget(_OrderForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Lig bitti veya kullanıcı çıkarıldı. Yerine başkası konmaz: emir,
    // kullanıcının seçmediği portföyden giderdi.
    if (_portfolio == null) _portfolioId = null;
  }

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  PortfolioSummary? get _portfolio =>
      widget.portfolios.where((item) => item.id == _portfolioId).firstOrNull;

  int get _quantityValue => int.tryParse(_quantity.text) ?? 0;

  /// Form değişince eski hata kalkar.
  void _change([VoidCallback? change]) => setState(() {
    change?.call();
    _fieldErrors = const {};
    _failure = null;
  });

  /// [sellable] okunamadıysa null: kararı backend verir.
  Map<String, String> _validate(int? sellable) {
    final quantity = _quantityValue;
    return {
      if (quantity < 1)
        'quantity': 'Adet en az 1 olmalı'
      else if (_side == OrderSide.sell &&
          sellable != null &&
          quantity > sellable)
        'quantity': sellable == 0
            ? 'Bu portföyde satabileceğin ${widget.instrument.symbol} yok'
            : 'En fazla ${Formatters.quantity(sellable)} adet satabilirsin',
      if (widget.canReadPortfolios && _portfolio == null)
        'portfolioId': 'Portföy seç',
    };
  }

  Future<void> _submit(int? sellable) async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    final errors = _validate(sellable);
    setState(() {
      _fieldErrors = errors;
      _failure = null;
      _busy = errors.isEmpty;
    });
    if (errors.isNotEmpty) return;

    // Emirlerim ve Portföy, emrin verildiği portföyle açılsın.
    final portfolio = _portfolio;
    if (portfolio != null) {
      ref.read(selectedPortfolioIdProvider.notifier).select(portfolio.id);
    }
    try {
      final order = await ref
          .read(orderActionsProvider)
          .create(
            OrderRequest(
              // 0: portföylerini okuyamayan geliştirici. Backend yetkiye
              // portföyden önce bakar, cevap 403'tür (FR-MOB-13).
              portfolioId: portfolio?.id ?? 0,
              instrumentId: widget.instrument.id,
              side: _side,
              quantity: _quantityValue,
            ),
          );
      if (!mounted) return;
      // Formun yerine geçer: geri tuşu varlık detayına döner.
      context.pushReplacement(
        Routes.orderResult,
        extra: OrderOutcome(order: order, portfolioName: portfolio?.name ?? ''),
      );
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _fieldErrors = e.fieldErrors;
          _failure = e;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Instrument(id: instrumentId, :symbol) = widget.instrument;
    final market = widget.market;
    final portfolio = _portfolio;
    final detail = portfolio == null
        ? null
        : ref.watch(portfolioProvider(portfolio.id));
    final sellable = switch (detail?.value) {
      final value? => value.holdingOf(instrumentId)?.availableQuantity ?? 0,
      null => null,
    };
    final isClosed = market != null && !market.isOpen;
    final styles = Theme.of(context).textTheme;

    return ActionBarBody(
      actions: ActionBar(
        child: Column(
          children: [
            if (_failure case final failure?)
              _Failure(failure, canSeeOrders: widget.canReadPortfolios),
            SubmitButton(
              label: isClosed ? 'Emri kuyruğa gönder' : 'Emri gönder',
              busyLabel: 'Emir gönderiliyor',
              busy: _busy,
              onPressed: () => _submit(sellable),
            ),
          ],
        ),
      ),
      children: [
        _PriceBand(instrument: widget.instrument, market: market),
        AppTabs(
          labels: [for (final side in OrderSide.values) side.label],
          selected: _side.index,
          onChanged: (index) {
            if (!_busy) _change(() => _side = OrderSide.values[index]);
          },
        ),
        const Divider(),
        const SizedBox(height: 20),
        if (isClosed)
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: InfoBox(
              message:
                  'Piyasa kapalı. Emrin bekleyen emir olarak kuyruğa alınır '
                  've piyasa açılınca sırayla gerçekleşir. Şimdiki fiyattan '
                  'değil, açılış fiyatından gerçekleşir. Bekleyen emir tutarı '
                  'veya adedi bloke edilir.',
              tone: InfoTone.yellow,
            ),
          ),
        if (widget.canReadPortfolios)
          PortfolioPicker(
            portfolios: widget.portfolios,
            selectedId: _portfolioId,
            enabled: !_busy,
            hasError: _fieldErrors.containsKey('portfolioId'),
            onChanged: (id) => _change(() => _portfolioId = id),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text('Portföy okunamıyor', style: styles.bodyLarge),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_fieldErrors['portfolioId'] case final error?)
                FieldErrorText(error),
              const SizedBox(height: 20),
              Text(
                'Kaç adet?',
                style: styles.bodyLarge!.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              QuantityField(
                controller: _quantity,
                enabled: !_busy,
                errorText: _fieldErrors['quantity'],
                onChanged: _change,
                onSubmitted: () => _submit(sellable),
              ),
              if (portfolio != null || !widget.canReadPortfolios)
                _Available(
                  side: _side,
                  portfolio: detail,
                  sellable: sellable,
                  onSellAll: _busy || sellable == null || sellable == 0
                      ? null
                      : () => _change(
                          () => QuantityField.write(_quantity, sellable),
                        ),
                ),
              const SizedBox(height: 20),
            ],
          ),
        ),
        _Estimate(
          quantity: _quantityValue,
          instrument: widget.instrument,
          market: market,
        ),
      ],
    );
  }
}

/// Üst bandın devamı: son fiyat ve piyasanın durumu.
class _PriceBand extends StatelessWidget {
  const _PriceBand({required this.instrument, required this.market});

  final Instrument instrument;
  final Market? market;

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    final colors = AppColors.of(context);
    final market = this.market;
    return Container(
      color: colors.band,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Son fiyat ${Formatters.price(instrument.currentPrice)} ₺',
              style: styles.bodyLarge!.copyWith(color: colors.onBandSoft),
            ),
          ),
          if (market != null) ...[
            const SizedBox(width: 12),
            Text(
              '${market.code} ${market.stateLabel.toLowerCase()}',
              style: styles.titleSmall!.copyWith(color: colors.onBand),
            ),
          ],
        ],
      ),
    );
  }
}

/// Alımda kullanılabilir nakit, satımda satılabilecek adet.
class _Available extends StatelessWidget {
  const _Available({
    required this.side,
    required this.portfolio,
    required this.sellable,
    required this.onSellAll,
  });

  final OrderSide side;

  /// Portföyleri okuma yetkisi yoksa null.
  final AsyncValue<Portfolio>? portfolio;
  final int? sellable;

  /// Satılacak adet yoksa null.
  final VoidCallback? onSellAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSell = side == OrderSide.sell;
    final value = switch (portfolio) {
      AsyncValue(:final value?) =>
        isSell
            ? '${Formatters.quantity(sellable ?? 0)} adet'
            : Formatters.money(value.availableCash),
      AsyncValue(isLoading: true) => 'yükleniyor',
      _ => 'okunamadı',
    };
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${isSell ? 'Satabileceğin' : 'Kullanılabilir nakit'}: $value',
              style: theme.textTheme.bodyMedium!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (isSell && onSellAll != null)
            TextButton(onPressed: onSellAll, child: const Text('Tümünü sat')),
        ],
      ),
    );
  }
}

class _Estimate extends StatelessWidget {
  const _Estimate({
    required this.quantity,
    required this.instrument,
    required this.market,
  });

  final int quantity;
  final Instrument instrument;
  final Market? market;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final soft = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final market = this.market;
    // Mobilin yaptığı tek hesap (M24): sadece fikir verir, sonuçta kullanılmaz.
    final amount = Formatters.money(quantity * instrument.currentPrice);
    return Container(
      color: AppColors.of(context).surfaceSoft,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Yaklaşık tutar', style: theme.textTheme.bodyMedium),
          const SizedBox(height: 4),
          // Uzun tutar kesilmez, sığana kadar küçülür.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(amount, style: theme.textTheme.headlineMedium),
          ),
          const SizedBox(height: 4),
          Text(
            [
              'Son fiyatla, komisyon hariç.',
              if (market != null)
                '${market.code} komisyonu '
                    '${Formatters.commissionRate(market.commissionRate)}.',
            ].join(' '),
            style: soft,
          ),
        ],
      ),
    );
  }
}

/// Butonun üstündeki hata kutusu ve gerekiyorsa Emirlerim bağlantısı.
class _Failure extends StatelessWidget {
  const _Failure(this.failure, {required this.canSeeOrders});

  final ApiException failure;
  final bool canSeeOrders;

  @override
  Widget build(BuildContext context) {
    final fields = failure.fieldErrors;
    // Yetki ve oturum mesajını oturum katmanı, alan hatasını alan gösterdi.
    if (failure.handledBySession ||
        fields.containsKey('quantity') ||
        fields.containsKey('portfolioId')) {
      return const SizedBox.shrink();
    }
    // Reddedilen emir de kaydedilir. Cevabı gelmeyen emir alınmış olabilir,
    // bu yüzden kendiliğinden yinelenmez (M27).
    final mayExist = failure.isNetwork || failure.status == 422;
    return Column(
      children: [
        InfoBox(
          message: failure.isNetwork
              ? 'Sunucudan cevap gelmedi, emrin alınmış olabilir. Yeniden '
                    "göndermeden önce Emirlerim'e bak."
              : failure.message,
          tone: InfoTone.red,
        ),
        if (mayExist && canSeeOrders)
          TextButton(
            onPressed: () => context.push(Routes.orders),
            child: const Text("Emirlerim'de gör"),
          )
        else
          const SizedBox(height: 12),
      ],
    );
  }
}
