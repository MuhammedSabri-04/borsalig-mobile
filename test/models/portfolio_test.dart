// P06 – Portföy modeli testleri
import 'package:borsalig_mobile/models/league_status.dart';
import 'package:borsalig_mobile/models/portfolio.dart';
import 'package:borsalig_mobile/models/portfolio_summary.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_portfolio_data.dart';

void main() {
  test('FR-PRT-02 kişisel portföyle emir verilir, etiketi yoktur', () {
    final summary = PortfolioSummary.fromJson({
      'id': 20,
      'leagueId': null,
      'leagueName': null,
      'leagueStatus': null,
      'leftAt': null,
      'cashBalance': 18042.52,
      'totalValue': 43514,
    });
    expect(summary.name, 'Kişisel portföy');
    expect(summary.totalValue, 43514.0);
    expect((summary.statusLabel, summary.notice), (null, null));
    expect(summary.canTrade, isTrue);
  });

  test('FR-PRT-02 ayrılınan ligin portföyüyle emir verilemez', () {
    final summary = PortfolioSummary.fromJson({
      'id': 21,
      'leagueId': 7,
      'leagueName': 'Kampüs Ligi',
      'leagueStatus': 'ACTIVE',
      'leftAt': '2026-12-20T09:00:00',
      'cashBalance': 0,
      'totalValue': 104285.40,
    });
    expect(summary.name, 'Kampüs Ligi');
    expect(summary.statusLabel, 'Ayrıldın');
    expect(summary.canTrade, isFalse);
    expect(summary.notice, 'Bu portföyle emir verilemez. Bu ligden ayrıldın.');
  });

  test('FR-LGE-25 lig durumu etiketi, emir hakkını ve açıklamayı belirler', () {
    expect(
      [
        for (final summary in [campusLeague, pendingLeague, finishedLeague])
          (summary.statusLabel, summary.canTrade, summary.notice),
      ],
      [
        ('Devam ediyor', true, null),
        (
          'Başlamadı',
          false,
          'Bu portföyle emir verilemez. Lig henüz başlamadı.',
        ),
        (
          'Bitti',
          false,
          'Bu lig bitti. Portföy değeri güncel fiyatla değişir, '
              'lig sonucun sıralamada sabittir.',
        ),
      ],
    );
  });

  test('NFR-API-03 bilinmeyen lig durumunda kod yazılır, emir önerilmez', () {
    final summary = leaguePortfolio(25, status: 'PAUSED');
    expect(LeagueStatus.fromCode('PAUSED'), isNull);
    expect(summary.statusLabel, 'PAUSED');
    expect(summary.canTrade, isFalse);
    expect(summary.notice, 'Bu portföyle emir verilemez.');
  });

  test('FR-PRT-03 portföyün değerleri ve pozisyonları cevaptan okunur', () {
    final portfolio = Portfolio.fromJson({
      'id': 20,
      'cashBalance': 18042.52,
      'reservedCash': 1847.85,
      'availableCash': 16194.67,
      'holdingsValue': 25472,
      'totalValue': 43514.52,
      'startingBalance': 43000,
      'profitLoss': 514.52,
      'yeniAlan': 1,
      'holdings': [
        {
          'instrumentId': 1,
          'symbol': 'THYAO',
          'name': 'Türk Hava Yolları',
          'marketCode': 'BIST',
          'quantity': 80,
          'reservedQuantity': 10,
          'availableQuantity': 70,
          'avgCost': 309.5,
          'currentPrice': 318.4,
          'marketValue': 25472,
          'profitLoss': 712,
          'profitLossPercent': 2.88,
        },
      ],
    });
    expect(
      (portfolio.cashBalance, portfolio.reservedCash, portfolio.availableCash),
      (18042.52, 1847.85, 16194.67),
    );
    final holding = portfolio.holdingOf(1)!;
    expect(
      (holding.quantity, holding.reservedQuantity, holding.availableQuantity),
      (80, 10, 70),
    );
    expect(holding.profitLossPercent, 2.88);
    expect(portfolio.holdingOf(2), isNull);
  });
}
