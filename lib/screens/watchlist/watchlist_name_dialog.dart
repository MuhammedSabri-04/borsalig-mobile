// P08 – Liste adı penceresi
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/utils/validators.dart';
import 'package:borsalig_mobile/models/watchlist.dart';
import 'package:borsalig_mobile/providers/watchlist_providers.dart';
import 'package:borsalig_mobile/widgets/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Yeni liste oluşturur, [renamed] verilirse onun adını değiştirir (FR-WCH-01,
/// 03). İsteği pencere gönderir, bu yüzden aynı addaki hata alanın altında
/// görünür. Başarıda backend'in döndürdüğü listeyi, vazgeçilince null verir.
/// Başarı mesajı açan ekranındır.
Future<Watchlist?> showWatchlistNameDialog(
  BuildContext context, {
  Watchlist? renamed,
}) => showDialog<Watchlist>(
  context: context,
  builder: (_) => _NameDialog(renamed: renamed),
);

class _NameDialog extends ConsumerStatefulWidget {
  const _NameDialog({required this.renamed});

  final Watchlist? renamed;

  @override
  ConsumerState<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends ConsumerState<_NameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.renamed?.name);
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    final actions = ref.read(watchlistActionsProvider);
    final renamed = widget.renamed;
    final name = _name.text.trim();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final list = renamed == null
          ? await actions.create(name)
          : await actions.rename(renamed.id, name);
      if (mounted) Navigator.pop(context, list);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.handledBySession
              ? null
              : e.fieldErrors['name'] ?? e.writeMessage;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.renamed == null;
    return PopScope(
      // Cevap beklenirken geri tuşu ve dışarı dokunma da kilitlidir.
      canPop: !_busy,
      child: AlertDialog(
        scrollable: true,
        title: Text(isNew ? 'Yeni liste' : 'Yeniden adlandır'),
        content: SizedBox(
          width: 400,
          child: Form(
            key: _formKey,
            child: AppTextField(
              label: 'Liste adı',
              controller: _name,
              enabled: !_busy,
              errorText: _error,
              validator: Validators.watchlistName,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: _submit,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.pop(context),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: Text(isNew ? 'Listeyi oluştur' : 'Adı kaydet'),
          ),
        ],
      ),
    );
  }
}
