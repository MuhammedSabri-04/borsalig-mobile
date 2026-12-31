// P08 – Alarm isteği
import 'package:borsalig_mobile/models/price_alert.dart';

/// `POST /alerts` gövdesi (API'de `DtoAlertIU`).
class AlertRequest {
  const AlertRequest({
    required this.instrumentId,
    required this.condition,
    required this.targetPrice,
  });

  final int instrumentId;
  final AlertCondition condition;
  final double targetPrice;

  Map<String, dynamic> toJson() => {
    'instrumentId': instrumentId,
    'condition': condition.code,
    'targetPrice': targetPrice,
  };
}
