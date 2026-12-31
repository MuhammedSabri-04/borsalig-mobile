// P07 – Lig modeli testleri
import 'package:borsalig_mobile/models/league.dart';
import 'package:borsalig_mobile/models/league_detail.dart';
import 'package:borsalig_mobile/models/league_rank.dart';
import 'package:borsalig_mobile/models/league_summary.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_league_data.dart';

final _left = DateTime(2027, 1, 5, 12);

Map<String, dynamic> _json({Object? status = 'ACTIVE', Object? role}) => {
  'id': 7,
  'name': 'Kampüs Ligi',
  'status': status,
  'startAt': '2026-12-14T10:00:00',
  'endAt': '2027-01-15T18:00:00',
  'startingBalance': 100000,
  'inviteCode': null,
  'ownerId': 9,
  'ownerName': 'Zeynep Arslan',
  'markets': [
    {'code': 'BIST', 'name': 'Borsa İstanbul'},
  ],
  'members': [
    {
      'userId': 9,
      'displayName': 'Zeynep Arslan',
      'role': 'OWNER',
      'joinedAt': '2026-12-13T21:05:00',
    },
    {
      'userId': 12,
      'displayName': 'Elif Demir',
      'role': 'MEMBER',
      'joinedAt': '2026-12-13T22:10:00',
    },
  ],
  'memberCount': 2,
  'myRole': role,
  'leftAt': null,
  'yeniAlan': 1,
};

void main() {
  test('FR-LGE-11 lig detayı cevaptan okunur', () {
    final league = League.fromJson(_json(role: 'MEMBER'));
    expect(
      (league.id, league.name, league.startingBalance, league.memberCount),
      (7, 'Kampüs Ligi', 100000.0, 2),
    );
    expect(league.startAt, DateTime(2026, 12, 14, 10));
    expect(league.endAt, DateTime(2027, 1, 15, 18));
    expect((league.inviteCode, league.leftAt), (null, null));
    expect((league.ownerId, league.ownerName), (9, 'Zeynep Arslan'));
    expect(league.markets.single.code, 'BIST');
    expect(
      [for (final item in league.members) (item.isOwner, item.roleLabel)],
      [(true, 'Kurucu'), (false, 'Üye')],
    );
  });

  test('FR-LGE-10 lig özeti cevaptan okunur, ayrılan lig bellidir', () {
    LeagueSummary summary(Object? leftAt) => LeagueSummary.fromJson({
      'id': 7,
      'name': 'Kampüs Ligi',
      'status': 'ACTIVE',
      'startAt': '2026-12-14T10:00:00',
      'endAt': '2027-01-15T18:00:00',
      'startingBalance': 100000.00,
      'memberCount': 8,
      'leftAt': leftAt,
    });
    expect(summary(null).hasLeft, isFalse);
    expect(summary(null).memberCount, 8);
    expect(summary('2026-12-20T09:00:00').hasLeft, isTrue);
  });

  // Tablonun satırları: rol, durum, ayrıldı mı → yönetebilir, ayrılabilir.
  for (final (role, status, leftAt, canManage, canLeave) in [
    ('OWNER', 'PENDING', null, true, false),
    ('OWNER', 'ACTIVE', null, false, false),
    ('OWNER', 'FINISHED', null, false, false),
    ('MEMBER', 'PENDING', null, false, true),
    ('MEMBER', 'ACTIVE', null, false, true),
    ('MEMBER', 'FINISHED', null, false, false),
    ('MEMBER', 'ACTIVE', _left, false, false),
    ('MEMBER', 'FINISHED', _left, false, false),
    (null, 'PENDING', null, false, false),
    (null, 'ACTIVE', null, false, false),
    (null, 'FINISHED', null, false, false),
  ]) {
    final who =
        '${role ?? 'üye değil'}, $status${leftAt == null ? '' : ', ayrılmış'}';
    final item = league(7, status: status, role: role, leftAt: leftAt);

    test('FR-LGE-08 $who: düzenleme, silme ve üye çıkarma $canManage', () {
      expect(item.canManage, canManage);
    });

    test('FR-LGE-24 $who: ayrılma $canLeave', () {
      expect(item.canLeave, canLeave);
      expect(item.hasLeft, leftAt != null);
    });
  }

  test('FR-LGE-25 durum etiketi cevaptan gelir', () {
    expect(
      [
        for (final status in ['PENDING', 'ACTIVE', 'FINISHED'])
          (
            league(7, status: status).statusLabel,
            summaryOf(league(7, status: status)).statusLabel,
            league(7, status: status).isPending,
            league(7, status: status).isActive,
            league(7, status: status).isFinished,
          ),
      ],
      [
        ('Başlamadı', 'Başlamadı', true, false, false),
        ('Devam ediyor', 'Devam ediyor', false, true, false),
        ('Bitti', 'Bitti', false, false, true),
      ],
    );
  });

  test(
    'NFR-API-03 bilinmeyen durum ve rol kod olarak yazılır, yetki vermez',
    () {
      for (final item in [
        League.fromJson(_json(status: 'PAUSED', role: 'OWNER')),
        League.fromJson(_json(status: 'PAUSED', role: 'MEMBER')),
        League.fromJson(_json(status: 'PENDING', role: 'REFEREE')),
      ]) {
        expect((item.canManage, item.canLeave), (false, false));
      }
      final paused = League.fromJson(_json(status: 'PAUSED'));
      expect((paused.status, paused.statusLabel), (null, 'PAUSED'));
      expect(
        (paused.isPending, paused.isActive, paused.isFinished),
        (false, false, false),
      );
      final referee = member(3, 'Ali', role: 'REFEREE');
      expect((referee.roleLabel, referee.isOwner), ('REFEREE', false));
    },
  );

  test('FR-LGE-16 kazanan, sırası 1 olan üyedir', () {
    LeagueDetail detail(List<LeagueRank> ranking) => LeagueDetail(
      league: league(7, status: 'FINISHED'),
      ranking: ranking,
      resultsReady: true,
    );
    expect(
      detail([rank(2), rank(1, name: 'Elif')]).winner!.displayName,
      'Elif',
    );
    expect(detail(const []).winner, isNull);
  });

  test('FR-LGE-12 sıralama satırı cevaptan okunur', () {
    final item = LeagueRank.fromJson({
      'rank': 3,
      'userId': 12,
      'displayName': 'Elif Demir',
      'totalValue': 104285.40,
      'profitLoss': -4285,
      'joinedAt': '2026-12-13T22:10:00',
      'yeniAlan': 1,
    });
    expect(
      (item.rank, item.userId, item.totalValue, item.profitLoss),
      (3, 12, 104285.4, -4285.0),
    );
  });
}
