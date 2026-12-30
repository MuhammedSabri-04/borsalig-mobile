// P06 – Portföy repository arayüzü
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/models/portfolio.dart';
import 'package:borsalig_mobile/models/portfolio_summary.dart';
import 'package:borsalig_mobile/models/trade.dart';

abstract interface class IPortfolioRepository {
  /// Kişisel portföy ve lig portföyleri.
  Future<List<PortfolioSummary>> getPortfolios();

  Future<Portfolio> getPortfolio(int id);

  /// Portföyün gerçekleşen işlemleri, yeniden eskiye.
  Future<PageResult<Trade>> getTrades(
    int portfolioId, {
    required int page,
    required int size,
  });
}
