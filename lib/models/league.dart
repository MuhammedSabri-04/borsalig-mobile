// P07 – Lig modeli
import 'package:borsalig_mobile/models/league_status.dart';

/// Ligde işlem yapılabilen piyasa (API'de `DtoLeagueMarket`).
class LeagueMarket {
  const LeagueMarket({required this.code, required this.name});

  factory LeagueMarket.fromJson(Map<String, dynamic> json) =>
      LeagueMarket(code: json['code'] as String, name: json['name'] as String);

  final String code;
  final String name;
}

/// Lig içi rol. Uygulama rolünden ayrıdır (06 bölüm 8).
enum _MemberRole {
  owner('OWNER', 'Kurucu'),
  member('MEMBER', 'Üye');

  const _MemberRole(this.code, this.label);

  final String code;
  final String label;

  static _MemberRole? fromCode(String? code) {
    for (final value in values) {
      if (value.code == code) return value;
    }
    return null;
  }
}

/// Ligin bir üyesi (API'de `DtoLeagueMember`).
class LeagueMember {
  const LeagueMember({
    required this.userId,
    required this.displayName,
    required this.roleCode,
    required this.joinedAt,
  });

  factory LeagueMember.fromJson(Map<String, dynamic> json) => LeagueMember(
    userId: json['userId'] as int,
    displayName: json['displayName'] as String,
    roleCode: json['role'] as String,
    joinedAt: DateTime.parse(json['joinedAt'] as String),
  );

  final int userId;
  final String displayName;
  final String roleCode;
  final DateTime joinedAt;

  bool get isOwner => _MemberRole.fromCode(roleCode) == _MemberRole.owner;

  /// Bilinmeyen rol gelirse kodu yazılır.
  String get roleLabel => _MemberRole.fromCode(roleCode)?.label ?? roleCode;
}

/// Lig detayı (API'de `DtoLeague`).
///
/// Ligin durumunu ve kullanıcının ligdeki yerini sadece bu sınıf yorumlar.
/// Ekranlar aşağıdaki getter'ları okur.
class League {
  const League({
    required this.id,
    required this.name,
    required this.statusCode,
    required this.startAt,
    required this.endAt,
    required this.startingBalance,
    required this.ownerId,
    required this.ownerName,
    required this.markets,
    required this.members,
    required this.memberCount,
    this.inviteCode,
    this.myRoleCode,
    this.leftAt,
  });

  factory League.fromJson(Map<String, dynamic> json) => League(
    id: json['id'] as int,
    name: json['name'] as String,
    statusCode: json['status'] as String,
    startAt: DateTime.parse(json['startAt'] as String),
    endAt: DateTime.parse(json['endAt'] as String),
    startingBalance: (json['startingBalance'] as num).toDouble(),
    ownerId: json['ownerId'] as int,
    ownerName: json['ownerName'] as String,
    markets: [
      for (final item in json['markets'] as List)
        LeagueMarket.fromJson(item as Map<String, dynamic>),
    ],
    members: [
      for (final item in json['members'] as List)
        LeagueMember.fromJson(item as Map<String, dynamic>),
    ],
    memberCount: json['memberCount'] as int,
    inviteCode: json['inviteCode'] as String?,
    myRoleCode: json['myRole'] as String?,
    leftAt: switch (json['leftAt']) {
      final String time => DateTime.parse(time),
      _ => null,
    },
  );

  final int id;
  final String name;
  final String statusCode;
  final DateTime startAt;
  final DateTime endAt;
  final double startingBalance;
  final int ownerId;
  final String ownerName;
  final List<LeagueMarket> markets;

  /// Katılma sırasıyla. Süren ligden ayrılanlar yoktur.
  final List<LeagueMember> members;
  final int memberCount;

  /// Sadece ligden ayrılmamış üyeye dolu gelir.
  final String? inviteCode;

  /// Üye olmayanda null. Süren ligden ayrılanda `MEMBER` kalır, bu yüzden
  /// [leftAt] ile birlikte okunur.
  final String? myRoleCode;
  final DateTime? leftAt;

  LeagueStatus? get status => LeagueStatus.fromCode(statusCode);

  /// Bilinmeyen durum gelirse kodu yazılır.
  String get statusLabel => status?.label ?? statusCode;

  bool get isPending => status == LeagueStatus.pending;
  bool get isActive => status == LeagueStatus.active;
  bool get isFinished => status == LeagueStatus.finished;

  bool get hasLeft => leftAt != null;

  _MemberRole? get _myRole => _MemberRole.fromCode(myRoleCode);

  /// Düzenleme, silme ve üye çıkarma (FR-LGE-08, 09, 21).
  bool get canManage => _myRole == _MemberRole.owner && isPending;

  /// Kurucu ve biten ligin üyesi ayrılamaz (FR-LGE-24).
  bool get canLeave =>
      _myRole == _MemberRole.member && !hasLeft && (isPending || isActive);
}
