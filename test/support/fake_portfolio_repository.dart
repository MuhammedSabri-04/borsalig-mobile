// P06 – Testler için sahte portföy repository'si
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/models/portfolio.dart';
import 'package:borsalig_mobile/models/portfolio_summary.dart';
import 'package:borsalig_mobile/models/trade.dart';
import 'package:borsalig_mobile/repositories/portfolio_repository.dart';

import 'test_portfolio_data.dart' as data;

/// Gelen istekleri kaydeder. [error] doluysa hata verir, [gate] doluysa test
/// onu tamamlayana kadar cevap vermez.
class FakePortfolioRepository implements IPortfolioRepository {
  FakePortfolioRepository({
    this.portfolios = const [data.personal],
    Map<int, Portfolio>? details,
    this.trades = const [],
  }) : details = details ?? {};

  List<PortfolioSummary> portfolios;

  /// Verilmeyen portföy için hazır örnek döner, [remove] edilen 404 alır.
  Map<int, Portfolio> details;
  List<Trade> trades;
  ApiException? error;

  /// Sadece portföy detayının hatası.
  ApiException? detailError;
  Completer<void>? gate;

  int listRequests = 0;
  final detailRequests = <int>[];
  final tradeRequests = <({int id, int page, int size})>[];

  /// Kullanıcı ligden çıkarıldı veya lig silindi: portföy artık yok.
  void remove(int id) => portfolios = [
    for (final item in portfolios)
      if (item.id != id) item,
  ];

  Future<T> _answer<T>(T Function() value, [ApiException? ownError]) async {
    final failure = ownError ?? error;
    final answer = failure == null ? value() : null;
    await gate?.future;
    if (failure != null) throw failure;
    return answer as T;
  }

  @override
  Future<List<PortfolioSummary>> getPortfolios() {
    listRequests++;
    return _answer(() => portfolios);
  }

  @override
  Future<Portfolio> getPortfolio(int id) {
    detailRequests.add(id);
    final exists = portfolios.any((item) => item.id == id);
    return _answer(
      () => details[id] ?? data.portfolio(id),
      exists
          ? detailError
          : const ApiException(status: 404, message: 'Portföy bulunamadı'),
    );
  }

  @override
  Future<PageResult<Trade>> getTrades(
    int portfolioId, {
    required int page,
    required int size,
  }) {
    tradeRequests.add((id: portfolioId, page: page, size: size));
    return _answer(
      () => PageResult(
        content: trades.skip(page * size).take(size).toList(),
        page: page,
        totalPages: (trades.length / size).ceil(),
      ),
    );
  }
}
