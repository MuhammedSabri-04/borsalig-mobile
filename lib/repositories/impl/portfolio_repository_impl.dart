// P06 – Portföy repository implementasyonu
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/models/portfolio.dart';
import 'package:borsalig_mobile/models/portfolio_summary.dart';
import 'package:borsalig_mobile/models/trade.dart';
import 'package:borsalig_mobile/repositories/portfolio_repository.dart';
import 'package:borsalig_mobile/services/api_client.dart';

class PortfolioRepositoryImpl implements IPortfolioRepository {
  PortfolioRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<PortfolioSummary>> getPortfolios() async {
    final data = await _api.get('/portfolios');
    return [
      for (final item in data as List)
        PortfolioSummary.fromJson(item as Map<String, dynamic>),
    ];
  }

  @override
  Future<Portfolio> getPortfolio(int id) async {
    final data = await _api.get('/portfolios/$id');
    return Portfolio.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<PageResult<Trade>> getTrades(
    int portfolioId, {
    required int page,
    required int size,
  }) async {
    final data = await _api.get(
      '/portfolios/$portfolioId/trades',
      query: {'page': page, 'size': size},
    );
    return PageResult.fromJson(data as Map<String, dynamic>, Trade.fromJson);
  }
}
