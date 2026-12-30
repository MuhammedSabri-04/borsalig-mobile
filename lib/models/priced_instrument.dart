// P05 – Fiyatının yönüyle varlık
import 'package:borsalig_mobile/models/instrument.dart';

/// Fiyatın son yenilemedeki yönü (FR-MOB-15). Günlük değişim değildir.
enum PriceDirection {
  up,
  down,
  none;

  /// [previous] yoksa (ilk yükleme) yön de yoktur.
  static PriceDirection between(double? previous, double current) {
    if (previous == null || previous == current) return none;
    return current > previous ? up : down;
  }
}

/// Piyasalar listesinin satırı.
class PricedInstrument {
  const PricedInstrument(this.instrument, [this.direction = .none]);

  final Instrument instrument;
  final PriceDirection direction;
}
