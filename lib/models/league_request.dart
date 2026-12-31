// P07 – Lig kurma ve düzenleme isteği

/// `POST /leagues` ve `PUT /leagues/{id}` gövdesi (API'de
/// `DtoLeagueCreateIU` ve `DtoLeagueUpdateIU`).
class LeagueRequest {
  const LeagueRequest({
    required this.name,
    required this.startAt,
    required this.endAt,
    required this.marketCodes,
    this.startingBalance,
  });

  final String name;

  /// Düzenlemede null: sonradan değişmez, gönderilmez (FR-LGE-07).
  final double? startingBalance;

  /// İstanbul saati. UTC `DateTime` verilmez: metni `Z` ile biter ve backend
  /// 400 döner (NFR-API-08).
  final DateTime startAt;
  final DateTime endAt;
  final List<String> marketCodes;

  Map<String, dynamic> toJson() => {
    'name': name,
    'startingBalance': ?startingBalance,
    'startAt': startAt.toIso8601String(),
    'endAt': endAt.toIso8601String(),
    'marketCodes': marketCodes,
  };
}
