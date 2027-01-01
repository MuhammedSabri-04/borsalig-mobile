// P13 – Duyuru yaz ve düzenle ekranı
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/core/utils/validators.dart';
import 'package:borsalig_mobile/models/announcement.dart';
import 'package:borsalig_mobile/models/announcement_request.dart';
import 'package:borsalig_mobile/providers/announcement_providers.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/widgets/action_bar.dart';
import 'package:borsalig_mobile/widgets/app_text_field.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/submit_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Duyuru yayınlar veya düzenler (FR-ANN-02, 03).
class AnnouncementFormScreen extends ConsumerStatefulWidget {
  const AnnouncementFormScreen({super.key, this.announcement});

  /// Listeden gelen duyuru. Null: yeni duyuru.
  final Announcement? announcement;

  @override
  ConsumerState<AnnouncementFormScreen> createState() =>
      _AnnouncementFormScreenState();
}

class _AnnouncementFormScreenState
    extends ConsumerState<AnnouncementFormScreen> {
  static const _fields = {'title', 'body'};

  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.announcement?.title);
  late final _body = TextEditingController(text: widget.announcement?.body);
  bool _busy = false;
  Map<String, String> _fieldErrors = const {};
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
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
    final announcement = widget.announcement;
    // Beklerken ekran kapanabilir, mesaj yine de gösterilir.
    final messages = ref.read(messageProvider.notifier);
    final actions = ref.read(announcementActionsProvider);
    final request = AnnouncementRequest(
      title: _title.text.trim(),
      body: _body.text.trim(),
    );
    setState(() => _busy = true);
    try {
      if (announcement == null) {
        await actions.create(request);
        messages.show('Duyuru yayınlandı');
      } else {
        await actions.update(announcement.id, request);
        messages.show('Duyuru güncellendi');
      }
      if (mounted) context.pop();
    } on ApiException catch (e) {
      if (mounted) _showFailure(e);
    }
  }

  void _showFailure(ApiException e) {
    final isOnField = e.fieldErrors.keys.any(_fields.contains);
    setState(() {
      _busy = false;
      _fieldErrors = e.fieldErrors;
      _error = isOnField || e.handledBySession ? null : e.writeMessage;
    });
    if (isOnField) _showFields();
  }

  /// Uzun metinde hatalı alan yukarıda, görünmeyen yerde kalabilir.
  void _showFields() => Scrollable.ensureVisible(_formKey.currentContext!);

  @override
  Widget build(BuildContext context) {
    final isNew = widget.announcement == null;
    return Scaffold(
      appBar: AppTopBar(
        title: isNew ? 'Yeni duyuru' : 'Duyuruyu düzenle',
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
                label: isNew ? 'Duyuruyu yayınla' : 'Kaydet',
                busyLabel: isNew ? 'Duyuru yayınlanıyor' : 'Kaydediliyor',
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
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    label: 'Başlık',
                    helper: '3 ile 100 karakter arası',
                    controller: _title,
                    enabled: !_busy,
                    errorText: _fieldErrors['title'],
                    validator: Validators.announcementTitle,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    label: 'Metin',
                    controller: _body,
                    enabled: !_busy,
                    errorText: _fieldErrors['body'],
                    validator: Validators.announcementBody,
                    textCapitalization: TextCapitalization.sentences,
                    minLines: 6,
                    maxLines: null,
                  ),
                  const SizedBox(height: 6),
                  _Remaining(_body),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kalan karakter. Backend gibi kırpılmış metnin `length`'ini sayar: Flutter'ın
/// kendi sayacı emojiyi tek sayardı.
///
/// `ValueListenableBuilder` metni dinler, her harfte formu değil sadece bu
/// satırı yeniden çizer.
class _Remaining extends StatelessWidget {
  const _Remaining(this.controller);

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) {
        final left =
            Validators.announcementBodyLimit - value.text.trim().length;
        return Text(
          left < 0
              ? '${Formatters.quantity(-left)} karakter fazla'
              : '${Formatters.quantity(left)} karakter kaldı',
          style: theme.textTheme.bodySmall!.copyWith(
            color: left < 0 ? scheme.error : scheme.onSurfaceVariant,
          ),
        );
      },
    );
  }
}
