// P06 – Adet alanı
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Ortada adet, iki yanında "−" ve "+". Hatayı altında gösterir.
class QuantityField extends StatelessWidget {
  const QuantityField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    this.enabled = true,
    this.errorText,
  });

  static const _maxDigits = 9;
  static const _buttonWidth = 60.0;
  static const _height = 56.0;

  /// Alandaki metnin sahibi ekrandır. `TextEditingController` yazılanı tutar
  /// ve dışarıdan değiştirmeyi sağlar.
  final TextEditingController controller;
  final VoidCallback onChanged;
  final VoidCallback onSubmitted;
  final bool enabled;
  final String? errorText;

  /// Alana dışarıdan adet yazar, imleci sona koyar.
  static void write(TextEditingController controller, int quantity) {
    final text = '$quantity';
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _step(int change) {
    final next = (int.tryParse(controller.text) ?? 0) + change;
    if (next < 1 || '$next'.length > _maxDigits) return;
    write(controller, next);
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borders = theme.inputDecorationTheme;
    final errorText = this.errorText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _StepButton(
              icon: Icons.remove,
              tooltip: 'Bir azalt',
              onPressed: enabled ? () => _step(-1) : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Semantics(
                label: 'Adet',
                child: TextField(
                  controller: controller,
                  enabled: enabled,
                  onChanged: (_) => onChanged(),
                  onSubmitted: (_) => onSubmitted(),
                  textInputAction: TextInputAction.done,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(_maxDigits),
                  ],
                  textAlign: TextAlign.center,
                  style: theme.textTheme.displaySmall,
                  decoration: InputDecoration(
                    constraints: const BoxConstraints(minHeight: _height),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 11,
                    ),
                    // Hata yazısı alanın değil satırın altındadır, burada
                    // sadece çerçeve kırmızı olur.
                    enabledBorder: errorText == null
                        ? null
                        : borders.errorBorder,
                    focusedBorder: errorText == null
                        ? null
                        : borders.focusedErrorBorder,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            _StepButton(
              icon: Icons.add,
              tooltip: 'Bir artır',
              onPressed: enabled ? () => _step(1) : null,
            ),
          ],
        ),
        if (errorText != null) FieldErrorText(errorText),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    // Adı simge taşır: ekran okuyucu butonla birlikte bir kez okur.
    excludeFromSemantics: true,
    child: OutlinedButton(
      style: OutlinedButton.styleFrom(
        fixedSize: const Size(
          QuantityField._buttonWidth,
          QuantityField._height,
        ),
        padding: EdgeInsets.zero,
      ),
      onPressed: onPressed,
      child: Icon(icon, size: 26, semanticLabel: tooltip),
    ),
  );
}

/// Form alanının altındaki kırmızı hata yazısı.
class FieldErrorText extends StatelessWidget {
  const FieldErrorText(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Semantics(
        liveRegion: true,
        child: Text(
          message,
          style: theme.textTheme.bodySmall!.copyWith(
            color: theme.colorScheme.error,
          ),
        ),
      ),
    );
  }
}
