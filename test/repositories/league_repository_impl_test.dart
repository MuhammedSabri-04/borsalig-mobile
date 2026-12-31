// P07 – Lig repository testleri
import 'dart:convert';

import 'package:borsalig_mobile/models/league_request.dart';
import 'package:borsalig_mobile/repositories/impl/league_repository_impl.dart';
import 'package:borsalig_mobile/services/api_client.dart';
import 'package:borsalig_mobile/services/token_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_http_adapter.dart';

const _league = {
  'id': 7,
  'name': 'Kampüs Ligi',
  'status': 'PENDING',
  'startAt': '2027-01-04T10:00:00',
  'endAt': '2027-01-29T18:00:00',
  'startingBalance': 100000.00,
  'inviteCode': 'KMP7X4QA',
  'ownerId': 9,
  'ownerName': 'Zeynep Arslan',
  'markets': <Object>[],
  'members': <Object>[],
  'memberCount': 1,
  'myRole': 'OWNER',
  'leftAt': null,
};

void main() {
  late FakeHttpAdapter http;
  late LeagueRepositoryImpl leagues;

  void answerWith(Object? data) {
    http = FakeHttpAdapter((_) => okAnswer(data));
    leagues = LeagueRepositoryImpl(
      ApiClient(
        baseUrl: 'https://example.com/api/v1',
        tokenStorage: TokenStorage(),
        httpAdapter: http,
      ),
    );
  }

  /// Tek isteğin metodu, yolu ve JSON'a çevrilmiş gövdesi.
  (String, String, Object?) sent() {
    final request = http.requests.single;
    return (
      request.method,
      request.path,
      request.data == null ? null : jsonDecode(jsonEncode(request.data)),
    );
  }

  LeagueRequest request({double? startingBalance}) => LeagueRequest(
    name: 'Kampüs Ligi',
    startingBalance: startingBalance,
    startAt: DateTime(2027, 1, 4, 10),
    endAt: DateTime(2027, 1, 29, 18, 30),
    marketCodes: const ['BIST', 'CRYPTO'],
  );

  test('FR-LGE-02 kurma gövdesinde zaman ofsetsiz gider', () async {
    answerWith(_league);
    final league = await leagues.createLeague(request(startingBalance: 100000));
    final (method, path, body) = sent();
    expect((method, path), ('POST', '/leagues'));
    final {'startAt': String startAt, 'endAt': String endAt} = body! as Map;
    // Saniyenin kesri sıfırdır, backend kabul eder. Ofset ise 400 alırdı.
    expect(startAt, startsWith('2027-01-04T10:00:00'));
    expect(endAt, startsWith('2027-01-29T18:30:00'));
    for (final time in [startAt, endAt]) {
      expect(time, isNot(matches(r'Z$|[+-]\d\d:\d\d$')));
    }
    expect(body, containsPair('name', 'Kampüs Ligi'));
    expect(body, containsPair('startingBalance', 100000));
    expect(body, containsPair('marketCodes', ['BIST', 'CRYPTO']));
    expect(league.id, 7);
  });

  test('FR-LGE-07 düzenleme gövdesinde başlangıç bakiyesi yoktur', () async {
    answerWith(_league);
    await leagues.updateLeague(7, request());
    final (method, path, body) = sent();
    expect((method, path), ('PUT', '/leagues/7'));
    expect((body! as Map).keys, {'name', 'startAt', 'endAt', 'marketCodes'});
  });

  test('FR-LGE-03 davet kodu yazıldığı gibi gider', () async {
    answerWith(_league);
    final league = await leagues.joinLeague('kmp7x4qa');
    expect(sent().$1, 'POST');
    expect(sent().$2, '/leagues/join');
    expect(sent().$3, {'inviteCode': 'kmp7x4qa'});
    expect(league.inviteCode, 'KMP7X4QA');
  });

  test('FR-LGE-21 silme isteği', () async {
    answerWith(null);
    await leagues.deleteLeague(7);
    expect(sent(), ('DELETE', '/leagues/7', null));
  });

  test('FR-LGE-22 ayrılma isteğinin gövdesi yoktur', () async {
    answerWith(null);
    await leagues.leaveLeague(7);
    expect(sent(), ('POST', '/leagues/7/leave', null));
  });

  test('FR-LGE-09 üye çıkarma isteği', () async {
    answerWith(null);
    await leagues.removeMember(7, 15);
    expect(sent(), ('DELETE', '/leagues/7/members/15', null));
  });

  test('FR-LGE-10 listede kapsam ve sayfa her zaman yazılır', () async {
    answerWith({
      'content': [_league],
      'page': 1,
      'size': 20,
      'totalElements': 41,
      'totalPages': 3,
    });
    final page = await leagues.getLeagues(scope: 'mine', page: 1, size: 20);
    expect(http.requests.single.path, '/leagues');
    expect(http.requests.single.queryParameters, {
      'scope': 'mine',
      'page': 1,
      'size': 20,
    });
    expect(page.content.single.name, 'Kampüs Ligi');
    expect(page.hasMore, isTrue);
  });

  test('FR-LGE-11 detay isteği', () async {
    answerWith(_league);
    expect((await leagues.getLeague(7)).ownerName, 'Zeynep Arslan');
    expect(sent(), ('GET', '/leagues/7', null));
  });

  test('FR-LGE-12 sıralama geldiği sırayla okunur', () async {
    Map<String, Object> row(int rank) => {
      'rank': rank,
      'userId': rank,
      'displayName': 'Üye $rank',
      'totalValue': 100000,
      'profitLoss': 0,
      'joinedAt': '2026-12-13T22:10:00',
    };
    answerWith([row(2), row(1), row(3)]);
    final ranking = await leagues.getRanking(7);
    expect([for (final item in ranking) item.rank], [2, 1, 3]);
    expect(sent(), ('GET', '/leagues/7/ranking', null));
  });
}
