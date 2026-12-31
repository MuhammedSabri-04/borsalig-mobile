// P08 – Takip listesine ekle ekranı, P09 – zil yok
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/instrument.dart';
import 'package:borsalig_mobile/models/watchlist.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/instrument_providers.dart';
import 'package:borsalig_mobile/providers/watchlist_providers.dart';
import 'package:borsalig_mobile/screens/watchlist/watchlist_name_dialog.dart';
import 'package:borsalig_mobile/widgets/action_bar.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/empty_state.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/instrument_summary.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/submit_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Varlığı seçilen listeye ekler (FR-WCH-05).
class AddToWatchlistScreen extends ConsumerStatefulWidget {
  const AddToWatchlistScreen({super.key, required this.instrumentId});

  final int instrumentId;

  @override
  ConsumerState<AddToWatchlistScreen> createState() =>
      _AddToWatchlistScreenState();
}

class _AddToWatchlistScreenState extends ConsumerState<AddToWatchlistScreen> {
  /// Eklenebilecek bir liste değilse ilk uygun liste seçili sayılır.
  int? _selectedId;
  bool _busy = false;
  String? _error;

  Future<void> _create() async {
    final created = await showWatchlistNameDialog(context);
    if (created == null || !mounted) return;
    try {
      // Yeni liste gelene kadar seçim yerinde kalır.
      await ref.read(watchlistsProvider.future);
    } on ApiException {
      // Seçenekler okunamadı, ekran son listeleri gösterir.
    }
    if (mounted) _select(created.id);
  }

  void _select(int? id) => setState(() {
    _selectedId = id;
    _error = null;
  });

  Future<void> _submit(Watchlist list, Instrument instrument) async {
    if (_busy) return;
    final messages = ref.read(messageProvider.notifier);
    final actions = ref.read(watchlistActionsProvider);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await actions.addItem(list.id, instrument.id);
      messages.show('${instrument.symbol}, ${list.name} listesine eklendi');
      if (mounted) context.pop();
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.handledBySession ? null : e.writeMessage;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final instrument = ref.watch(instrumentProvider(widget.instrumentId));
    final lists = ref.watch(watchlistsProvider);
    final all = <AsyncValue<Object>>[instrument, lists];
    final failed = all
        .where((value) => !value.hasValue && value.hasError && !value.isLoading)
        .firstOrNull;
    return Scaffold(
      appBar: const AppTopBar(
        title: 'Takip listesine ekle',
        showBack: true,
        showBell: false,
      ),
      body: failed != null
          ? ErrorView(
              error: failed.error!,
              onRetry: () => ref
                ..invalidate(instrumentProvider(widget.instrumentId))
                ..invalidate(watchlistsProvider),
            )
          : !all.every((value) => value.hasValue)
          ? const LoadingView()
          : lists.requireValue.isEmpty
          ? EmptyState(
              title: 'Henüz listen yok',
              actions: [
                FilledButton(
                  onPressed: _create,
                  child: const Text('Liste oluştur'),
                ),
              ],
            )
          : _form(instrument.requireValue, lists.requireValue),
    );
  }

  Widget _form(Instrument instrument, List<Watchlist> lists) {
    final suitable = lists.where((list) => !list.contains(instrument.id));
    final selected =
        suitable.where((list) => list.id == _selectedId).firstOrNull ??
        suitable.firstOrNull;
    return ActionBarBody(
      actions: ActionBar(
        child: Column(
          children: [
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InfoBox(message: error, tone: InfoTone.red),
              ),
            if (selected == null)
              const SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: null,
                  child: Text('Listeye ekle'),
                ),
              )
            else
              SubmitButton(
                label: '${selected.name} listesine ekle',
                busyLabel: 'Ekleniyor',
                busy: _busy,
                onPressed: () => _submit(selected, instrument),
              ),
          ],
        ),
      ),
      children: [
        InstrumentSummary(instrument: instrument),
        const SizedBox(height: 8),
        // `RadioGroup` seçili değeri tutar, altındaki seçenekler ona bakar.
        RadioGroup<int>(
          groupValue: selected?.id,
          onChanged: _select,
          child: Column(
            children: [
              for (final list in lists)
                _ListOption(
                  list: list,
                  isAdded: list.contains(instrument.id),
                  enabled: !_busy,
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: OutlinedButton(
            onPressed: _busy ? null : _create,
            child: const Text('Yeni liste'),
          ),
        ),
      ],
    );
  }
}

class _ListOption extends StatelessWidget {
  const _ListOption({
    required this.list,
    required this.isAdded,
    required this.enabled,
  });

  final Watchlist list;

  /// Varlık bu listede zaten var, seçilemez.
  final bool isAdded;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final soft = theme.colorScheme.onSurfaceVariant;
    return RadioListTile<int>(
      value: list.id,
      enabled: enabled && !isAdded,
      contentPadding: const EdgeInsets.only(left: 8, right: 20),
      title: Text(
        list.name,
        style: theme.textTheme.bodyLarge!.copyWith(
          color: isAdded ? soft : null,
        ),
      ),
      secondary: isAdded
          ? Text(
              'Listede var',
              style: theme.textTheme.bodySmall!.copyWith(color: soft),
            )
          : null,
    );
  }
}
