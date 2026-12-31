// P07 – Tarih ve saat alanı
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:flutter/material.dart';

/// Dokununca önce tarih, sonra saat seçtirir. Seçilen değer İstanbul
/// saatidir, dönüştürülmez (M27).
class DateTimeField extends StatelessWidget {
  const DateTimeField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.errorText,
  });

  static const _defaultTime = TimeOfDay(hour: 10, minute: 0);

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final bool enabled;
  final String? errorText;

  /// Pencerelerden biri kapatılırsa değer değişmez.
  Future<void> _pick(BuildContext context) async {
    final value = this.value;
    // `showDatePicker` Flutter'ın hazır takvimidir, seçilen günü döner.
    final day = await showDatePicker(
      context: context,
      initialDate: value,
      // Geçmiş gün kapatılmaz: "geçmiş" cihaz saatine göre belirlenirdi.
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (day == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: value == null ? _defaultTime : TimeOfDay.fromDateTime(value),
    );
    if (time == null || !context.mounted) return;
    onChanged(DateTime(day.year, day.month, day.day, time.hour, time.minute));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final value = this.value;
    // Etiket, değer ve hata ekran okuyucuda tek butondur.
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              label,
              style: text.bodyMedium!.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 5),
            InkWell(
              onTap: enabled ? () => _pick(context) : null,
              child: InputDecorator(
                decoration: InputDecoration(
                  enabled: enabled,
                  errorText: errorText,
                  suffixIcon: const Icon(Icons.calendar_today_outlined),
                ),
                child: Text(
                  value == null
                      ? 'Tarih ve saat seç'
                      : Formatters.dateTime(value),
                  style: value == null
                      ? text.bodyLarge!.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        )
                      : text.bodyLarge,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
