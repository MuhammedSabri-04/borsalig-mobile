// P10 – Testler için sahte rapor repository'si
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/report.dart';
import 'package:borsalig_mobile/repositories/report_repository.dart';

const sampleReport = Report(
  activeUserCount: 47,
  activeLeagueCount: 9,
  todayTradeCount: 164,
  todayVolume: 777135.75,
  topInstruments: [TopInstrument(symbol: 'THYAO', tradeCount: 38)],
  volumeByMarket: [MarketVolume(marketCode: 'BIST', volume: 777135.75)],
);

/// Gelen istekleri sayar. [error] doluysa hata verir, [gate] doluysa test onu
/// tamamlayana kadar cevap vermez.
class FakeReportRepository implements IReportRepository {
  Report report = sampleReport;
  ApiException? error;
  Completer<void>? gate;

  int requests = 0;

  @override
  Future<Report> getReport() async {
    requests++;
    // Cevap istek anında belirlenir: test sonradan değiştirirse eski cevap gelir.
    final failure = error;
    final answer = report;
    await gate?.future;
    if (failure != null) throw failure;
    return answer;
  }
}
