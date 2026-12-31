// P08 – Testler için sahte alarm repository'si
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/alert_request.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/models/price_alert.dart';
import 'package:borsalig_mobile/repositories/alert_repository.dart';

const alertNotFound = ApiException(status: 404, message: 'Alarm bulunamadı');

PriceAlert alert(
  int id, {
  int instrumentId = 11,
  String symbol = 'BTC',
  String condition = 'ABOVE',
  double targetPrice = 95000,
  DateTime? triggeredAt,
}) => PriceAlert(
  id: id,
  instrumentId: instrumentId,
  symbol: symbol,
  name: '$symbol adı',
  conditionCode: condition,
  targetPrice: targetPrice,
  active: triggeredAt == null,
  createdAt: DateTime(2026, 12, 24, 13, 48),
  triggeredAt: triggeredAt,
);

/// Gelen istekleri kaydeder, yazma işlemlerini sahte alarmlara uygular.
/// [error] doluysa hata verir, [gate] doluysa test onu tamamlayana kadar
/// cevap vermez.
class FakeAlertRepository implements IAlertRepository {
  FakeAlertRepository({List<PriceAlert>? alerts}) : alerts = alerts ?? [];

  /// Yeniden eskiye.
  List<PriceAlert> alerts;
  ApiException? error;

  /// Sadece yazma işlemlerinin hatası.
  ApiException? writeError;
  Completer<void>? gate;

  final listRequests = <({int page, int size})>[];
  final created = <AlertRequest>[];
  final deleted = <int>[];

  Future<T> _answer<T>(T Function() value, [ApiException? ownError]) async {
    // Cevap istek anında belirlenir: test sonradan değiştirirse eski cevap gelir.
    final failure = ownError ?? error;
    final answer = failure == null ? value() : null;
    await gate?.future;
    if (failure != null) throw failure;
    return answer as T;
  }

  @override
  Future<PageResult<PriceAlert>> getAlerts({
    required int page,
    required int size,
  }) {
    listRequests.add((page: page, size: size));
    return _answer(
      () => PageResult(
        content: alerts.skip(page * size).take(size).toList(),
        page: page,
        totalPages: (alerts.length / size).ceil(),
      ),
    );
  }

  @override
  Future<PriceAlert> createAlert(AlertRequest request) {
    created.add(request);
    return _answer(() {
      final next = alert(
        500 + created.length,
        instrumentId: request.instrumentId,
        condition: request.condition.code,
        targetPrice: request.targetPrice,
      );
      alerts = [next, ...alerts];
      return next;
    }, writeError);
  }

  @override
  Future<void> deleteAlert(int id) {
    deleted.add(id);
    final exists = alerts.any((item) => item.id == id);
    return _answer(
      () => alerts = [
        for (final item in alerts)
          if (item.id != id) item,
      ],
      writeError ?? (exists ? null : alertNotFound),
    );
  }
}
