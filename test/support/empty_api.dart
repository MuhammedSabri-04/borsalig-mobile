// P10 – Testler için boş backend
import 'fake_http_adapter.dart';

/// Hesabı yeni açılmış kullanıcının backend'i: listeler boş, rapor sıfırdır.
/// Girişli her test önce ana sayfayı açar; kendi verisini vermeyen test onun
/// isteklerini buradan karşılar.
FakeHttpAdapter emptyApi() => FakeHttpAdapter(
  (request) => okAnswer(switch (request.path) {
    '/markets' || '/portfolios' || '/sectors' || '/watchlists' => <Object>[],
    '/admin/reports' => {
      'userCount': 0,
      'activeLeagueCount': 0,
      'todayTradeCount': 0,
      'todayVolume': 0,
      'topInstruments': <Object>[],
      'volumeByMarket': <Object>[],
    },
    _ => {
      'content': <Object>[],
      'page': 0,
      'size': 20,
      'totalElements': 0,
      'totalPages': 0,
    },
  }),
);
