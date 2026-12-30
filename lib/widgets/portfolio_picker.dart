// P06 – Portföy seçici
import 'package:borsalig_mobile/models/portfolio_summary.dart';
import 'package:borsalig_mobile/widgets/select_menu.dart';
import 'package:flutter/material.dart';

/// Kişisel portföy ilk sırada, ardından lig portföyleri durumlarıyla
/// (FR-PRT-02). Emir formu, Emirlerim ve Portföy aynı seçiciyi kullanır.
class PortfolioPicker extends StatelessWidget {
  const PortfolioPicker({
    super.key,
    required this.portfolios,
    required this.selectedId,
    required this.onChanged,
    this.onBand = false,
    this.enabled = true,
    this.hasError = false,
  });

  final List<PortfolioSummary> portfolios;

  /// Listede yoksa "Portföy seç" yazar, yerine başkası gösterilmez.
  final int? selectedId;
  final ValueChanged<int> onChanged;

  /// Petrol bant üstünde çerçevesiz ve açık renk çizilir.
  final bool onBand;
  final bool enabled;
  final bool hasError;

  @override
  Widget build(BuildContext context) => SelectMenu<int?>(
    label: 'Portföy',
    hint: 'Portföy seç',
    framed: !onBand,
    onBand: onBand,
    enabled: enabled,
    hasError: hasError,
    selected: selectedId,
    onChanged: (id) => onChanged(id!),
    options: [
      for (final item in [
        ...portfolios.where((item) => item.isPersonal),
        ...portfolios.where((item) => !item.isPersonal),
      ])
        SelectOption(item.id, item.name, note: item.statusLabel),
    ],
  );
}
