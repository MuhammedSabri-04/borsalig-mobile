// P04 – Form alanı, P07 – sayı, kod ve kilitli alan
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Etiketi her zaman üstünde görünen form alanı.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.helper,
    this.errorText,
    this.obscure = false,
    this.enabled = true,
    this.autocorrect = true,
    this.suffixText,
    this.validator,
    this.keyboardType,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? helper;

  /// Backend'den gelen alan hatası. [validator]'ın hatası varsa o görünür.
  final String? errorText;

  /// Şifre alanı: yazı gizlidir, sağdaki simgeyle gösterilir.
  final bool obscure;
  final bool enabled;

  /// Kelime olmayan metinde (ör. davet kodu) kapatılır.
  final bool autocorrect;

  /// Alanın içinde, sağda duran kısa not.
  final String? suffixText;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final VoidCallback? onSubmitted;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _hidden = widget.obscure;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final isPlainText =
        widget.autocorrect &&
        !widget.obscure &&
        widget.keyboardType != TextInputType.emailAddress;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Ekran okuyucu etiketi alanla birlikte okur, ikinci kez okumaz.
        ExcludeSemantics(
          child: Text(
            widget.label,
            style: text.bodyMedium!.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 5),
        Semantics(
          label: widget.label,
          child: TextFormField(
            controller: widget.controller,
            enabled: widget.enabled,
            obscureText: _hidden,
            autocorrect: isPlainText,
            enableSuggestions: isPlainText,
            keyboardType: widget.keyboardType,
            inputFormatters: widget.inputFormatters,
            textCapitalization: widget.textCapitalization,
            textInputAction: widget.textInputAction,
            autofillHints: widget.autofillHints,
            style: text.bodyLarge,
            validator: widget.validator,
            autovalidateMode: AutovalidateMode.onUserInteractionIfError,
            onFieldSubmitted: (_) => widget.onSubmitted?.call(),
            decoration: InputDecoration(
              helperText: widget.helper,
              errorText: widget.errorText,
              suffixText: widget.suffixText,
              suffixStyle: text.bodySmall!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              suffixIcon: widget.obscure
                  ? IconButton(
                      tooltip: _hidden ? 'Şifreyi göster' : 'Şifreyi gizle',
                      onPressed: () => setState(() => _hidden = !_hidden),
                      icon: Icon(
                        _hidden
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}
