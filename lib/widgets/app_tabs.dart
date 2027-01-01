// P05 – Sekme şeridi, P08 – kendi genişliğinde sekmeler,
// P12 – sayılı sekmeler
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/widgets/equal_columns.dart';
import 'package:flutter/material.dart';

/// Yan yana sekmeler. Seçili olanın altında 4 dp çizgi vardır.
class AppTabs extends StatelessWidget {
  const AppTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.onBand = false,
    this.equalWidth = true,
    this.counts,
    this.semanticLabels,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  /// Petrol bant üstündeyse yazı ve çizgi açık renktir.
  final bool onBand;

  /// Metinleri kullanıcının yazdığı sekmelerde false: her sekme kendi metni
  /// kadar geniştir, şerit yana kayar. Yoksa tek uzun ad hepsini genişletirdi.
  final bool equalWidth;

  /// Verilirse her sekmenin metninin üstünde büyük yazılır, şerit 72 dp olur.
  final List<int>? counts;

  /// Ekran okuyucunun metin yerine okuduğu cümleler.
  final List<String>? semanticLabels;

  @override
  Widget build(BuildContext context) {
    final tabs = [
      for (final (index, label) in labels.indexed)
        _Tab(
          label: label,
          count: counts?[index],
          semanticLabel: semanticLabels?[index],
          selected: index == selected,
          onBand: onBand,
          onTap: () => onChanged(index),
        ),
    ];
    return equalWidth
        ? EqualColumns(children: tabs)
        : _ScrollingTabs(selected: selected, children: tabs);
  }
}

/// Yana kayan şerit. Seçilen sekme kendini ekranın içine getirir.
class _ScrollingTabs extends StatelessWidget {
  const _ScrollingTabs({required this.selected, required this.children});

  final int selected;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          for (final (index, tab) in children.indexed)
            _KeptVisible(
              selected: index == selected,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: tab,
              ),
            ),
        ],
      ),
    ),
  );
}

class _KeptVisible extends StatefulWidget {
  const _KeptVisible({required this.selected, required this.child});

  final bool selected;
  final Widget child;

  @override
  State<_KeptVisible> createState() => _KeptVisibleState();
}

class _KeptVisibleState extends State<_KeptVisible> {
  @override
  void initState() {
    super.initState();
    if (widget.selected) _show();
  }

  @override
  void didUpdateWidget(_KeptVisible oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected && !oldWidget.selected) _show();
  }

  /// Sekmenin yeri çizimden sonra belli olur.
  void _show() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    // `Scrollable.ensureVisible` sayfanın kendisini de kaydırırdı, burada
    // sadece şerit kayar.
    Scrollable.of(context).position.ensureVisible(
      context.findRenderObject()!,
      alignment: 0.5,
      duration: const Duration(milliseconds: 200),
    );
  });

  @override
  Widget build(BuildContext context) => widget.child;
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.count,
    required this.semanticLabel,
    required this.selected,
    required this.onBand,
    required this.onTap,
  });

  final String label;
  final int? count;
  final String? semanticLabel;
  final bool selected;
  final bool onBand;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AppColors.of(context);
    final (active, passive, line) = onBand
        ? (colors.onBand, colors.onBandSoft, colors.accent)
        : (scheme.primary, scheme.onSurfaceVariant, scheme.primary);
    final color = selected ? active : passive;
    final count = this.count;
    final text = Text(
      label,
      maxLines: 1,
      softWrap: false,
      style:
          (selected ? theme.textTheme.titleSmall! : theme.textTheme.bodyLarge!)
              .copyWith(color: color),
    );
    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: BoxConstraints(minHeight: count == null ? 48 : 72),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? line : Colors.transparent,
                width: 4,
              ),
            ),
          ),
          child: ExcludeSemantics(
            excluding: semanticLabel != null,
            child: count == null
                ? text
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$count',
                        style: theme.textTheme.headlineMedium!.copyWith(
                          color: color,
                        ),
                      ),
                      text,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
