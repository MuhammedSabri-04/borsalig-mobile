// P06 – Testlerde kullanılan örnek portföyler, emirler ve işlemler
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/models/portfolio.dart';
import 'package:borsalig_mobile/models/portfolio_summary.dart';
import 'package:borsalig_mobile/models/trade.dart';

const personal = PortfolioSummary(id: 20, totalValue: 100976.02);

PortfolioSummary leaguePortfolio(
  int id, {
  String name = 'Kampüs Ligi',
  String status = 'ACTIVE',
  DateTime? leftAt,
}) => PortfolioSummary(
  id: id,
  totalValue: 104285.4,
  leagueId: id + 100,
  leagueName: name,
  leagueStatusCode: status,
  leftAt: leftAt,
);

final campusLeague = leaguePortfolio(21);
final pendingLeague = leaguePortfolio(
  22,
  name: 'Bahar Ligi',
  status: 'PENDING',
);
final finishedLeague = leaguePortfolio(
  23,
  name: 'Güz Ligi',
  status: 'FINISHED',
);
final leftLeague = leaguePortfolio(
  24,
  name: 'Yaz Ligi',
  leftAt: DateTime(2026, 12, 20, 9),
);

Holding holding(
  int instrumentId,
  String symbol, {
  int quantity = 80,
  int reserved = 0,
  double avgCost = 309.5,
  double currentPrice = 318.4,
  double marketValue = 25472,
  double profitLoss = 712,
  double profitLossPercent = 2.88,
}) => Holding(
  instrumentId: instrumentId,
  symbol: symbol,
  name: '$symbol şirketi',
  marketCode: 'BIST',
  quantity: quantity,
  reservedQuantity: reserved,
  availableQuantity: quantity - reserved,
  avgCost: avgCost,
  currentPrice: currentPrice,
  marketValue: marketValue,
  profitLoss: profitLoss,
  profitLossPercent: profitLossPercent,
);

Portfolio portfolio(
  int id, {
  double cashBalance = 18042.52,
  double reservedCash = 1847.85,
  double availableCash = 16194.67,
  double holdingsValue = 82933.5,
  double totalValue = 100976.02,
  double startingBalance = 100000,
  double profitLoss = 976.02,
  List<Holding>? holdings,
}) => Portfolio(
  id: id,
  cashBalance: cashBalance,
  reservedCash: reservedCash,
  availableCash: availableCash,
  holdingsValue: holdingsValue,
  totalValue: totalValue,
  startingBalance: startingBalance,
  profitLoss: profitLoss,
  holdings: holdings ?? [holding(1, 'THYAO')],
);

/// Hiç işlem yapmamış kullanıcının portföyü.
Portfolio newPortfolio(int id) => portfolio(
  id,
  cashBalance: 100000,
  reservedCash: 0,
  availableCash: 100000,
  holdingsValue: 0,
  totalValue: 100000,
  profitLoss: 0,
  holdings: const [],
);

final _createdAt = DateTime(2026, 12, 24, 14, 5);
final _executedAt = DateTime(2026, 12, 24, 14, 31);

/// Durumuna göre dolu olması gereken alanlarıyla bir emir.
Order order(
  int id, {
  String symbol = 'THYAO',
  int instrumentId = 1,
  int portfolioId = 20,
  OrderSide side = OrderSide.buy,
  OrderStatus status = OrderStatus.filled,
  int quantity = 10,
  double price = 318.4,
  double commission = 6.37,
  double reservedAmount = 1847.85,
  String rejectReason = 'Yetersiz bakiye',
}) => Order(
  id: id,
  portfolioId: portfolioId,
  instrumentId: instrumentId,
  symbol: symbol,
  sideCode: side.code,
  quantity: quantity,
  statusCode: status.code,
  createdAt: _createdAt,
  price: status == .filled ? price : null,
  commission: status == .filled ? commission : null,
  executedAt: status == .filled ? _executedAt : null,
  rejectReason: status == .rejected ? rejectReason : null,
  reservedAmount: status == .pending && side == .buy ? reservedAmount : null,
  reservedQuantity: status == .pending && side == .sell ? quantity : null,
);

/// Sayfalama testleri için [count] emir, yeniden eskiye.
List<Order> manyOrders(int count) => [
  for (var id = count; id > 0; id--) order(id, symbol: 'V$id'),
];

Trade trade(
  int id, {
  String symbol = 'ETH',
  OrderSide side = OrderSide.buy,
  int quantity = 5,
  double price = 3460,
  double commission = 17.3,
}) => Trade(
  id: id,
  orderId: id + 100,
  instrumentId: 12,
  symbol: symbol,
  sideCode: side.code,
  quantity: quantity,
  price: price,
  commission: commission,
  executedAt: _executedAt,
);

List<Trade> manyTrades(int count) => [
  for (var id = count; id > 0; id--) trade(id, symbol: 'V$id'),
];
