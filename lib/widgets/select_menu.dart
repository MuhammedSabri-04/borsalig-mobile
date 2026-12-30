// P05 – Açılır seçim listesi, P06 – portföy seçicinin ekleri
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class SelectOption<T> {
  const SelectOption(this.value, this.label, {this.note});

  final T value;
  final String label;

  /// Etiketin sağındaki kısa durum. Yer azsa etiket kısalır, bu kısalmaz.
  final String? note;
}

/// Seçili değeri gösteren satır, dokununca seçenekler açılır.
///
/// `PopupMenuButton` kullanılmaz: o `null` değerini "vazgeçildi" sayar, burada
/// ise `null` "hepsi" demektir.
class SelectMenu<T> extends StatelessWidget {
  const SelectMenu({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.hint = '',
    this.framed = false,
    this.onBand = false,
    this.enabled = true,
    this.hasError = false,
  });

  /// Sayfanın yan boşluğu. Menü de bu kadar içeridedir: Flutter ekranın iki
  /// kenarında 8 dp boş bırakır, tam genişlikteki menünün sağı kesilirdi.
  static const _sidePadding = 20.0;

  /// Ekran okuyucunun değerden önce okuduğu ad, ör. "Sektör".
  final String label;
  final List<SelectOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;

  /// Seçili değer seçeneklerde yoksa yazılır.
  final String hint;

  /// Form alanı gibi çerçeveli, [label] içinde yazılı.
  final bool framed;

  /// Petrol bant üstündeyse yazı ve simge açık renktir.
  final bool onBand;
  final bool enabled;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final menuWidth = constraints.maxWidth - 2 * _sidePadding;
        return MenuAnchor(
          alignmentOffset: const Offset(_sidePadding, 0),
          style: MenuStyle(
            backgroundColor: WidgetStatePropertyAll(scheme.surface),
            elevation: const WidgetStatePropertyAll(0),
            // Uzun liste ekranı kaplamaz, kendi içinde kayar.
            maximumSize: WidgetStatePropertyAll(Size(menuWidth, 48 * 6.5)),
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(
                borderRadius: const BorderRadius.all(Radius.circular(4)),
                side: BorderSide(color: scheme.outlineVariant),
              ),
            ),
          ),
          menuChildren: [
            for (final option in options)
              _MenuRow(
                option: option,
                selected: option.value == selected,
                width: menuWidth,
                onPressed: () => onChanged(option.value),
              ),
          ],
          builder: (context, menu, _) => Semantics(
            button: true,
            enabled: enabled,
            expanded: menu.isOpen,
            label: label,
            child: InkWell(
              onTap: enabled
                  ? () => menu.isOpen ? menu.close() : menu.open()
                  : null,
              child: framed
                  ? Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: _sidePadding,
                      ),
                      constraints: const BoxConstraints(minHeight: 52),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.all(
                          Radius.circular(4),
                        ),
                        border: Border.all(
                          width: 1.5,
                          color: hasError
                              ? scheme.error
                              : enabled
                              ? scheme.outline
                              : scheme.outlineVariant,
                        ),
                      ),
                      child: _value(context, isOpen: menu.isOpen),
                    )
                  : Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: _sidePadding,
                        vertical: 8,
                      ),
                      child: _value(context, isOpen: menu.isOpen),
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _value(BuildContext context, {required bool isOpen}) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AppColors.of(context);
    final color = onBand ? colors.onBand : scheme.onSurface;
    final softColor = onBand ? colors.onBandSoft : scheme.onSurfaceVariant;
    final current = options
        .where((option) => option.value == selected)
        .firstOrNull;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (framed)
                // Ekran okuyucu etiketi zaten okur.
                ExcludeSemantics(
                  child: Text(
                    label,
                    style: theme.textTheme.labelSmall!.copyWith(
                      color: softColor,
                    ),
                  ),
                ),
              Text(
                current?.label ?? hint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyLarge!.copyWith(
                  color: enabled ? color : softColor,
                  fontWeight: framed || onBand ? FontWeight.w600 : null,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        if (current?.note case final note?) ...[
          Text(
            note,
            style: theme.textTheme.bodySmall!.copyWith(color: softColor),
          ),
          const SizedBox(width: 8),
        ],
        Icon(isOpen ? Icons.expand_less : Icons.expand_more, color: softColor),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.option,
    required this.selected,
    required this.width,
    required this.onPressed,
  });

  final SelectOption<Object?> option;
  final bool selected;
  final double width;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final note = option.note;
    return Semantics(
      selected: selected,
      child: MenuItemButton(
        style: MenuItemButton.styleFrom(
          minimumSize: Size(width, 48),
          // Menü, uzun etikette satırı kendinden geniş çizerdi.
          maximumSize: Size(width, double.infinity),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          foregroundColor: scheme.onSurface,
          textStyle: selected
              ? theme.textTheme.titleSmall
              : theme.textTheme.bodyLarge,
        ),
        trailingIcon: selected
            ? Icon(Icons.check, color: scheme.primary)
            : null,
        onPressed: onPressed,
        child: note == null
            ? Text(option.label)
            : Row(
                children: [
                  Expanded(
                    child: Text(
                      option.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    note,
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
