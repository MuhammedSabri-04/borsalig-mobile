// P07 – Lig detayı ekranı testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/league.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/providers/order_providers.dart';
import 'package:borsalig_mobile/providers/portfolio_providers.dart';
import 'package:borsalig_mobile/screens/leagues/league_detail_screen.dart';
import 'package:borsalig_mobile/screens/leagues/league_form_screen.dart';
import 'package:borsalig_mobile/screens/leagues/leagues_screen.dart';
import 'package:borsalig_mobile/screens/portfolio/portfolio_screen.dart';
import 'package:borsalig_mobile/widgets/action_bar.dart';
import 'package:borsalig_mobile/widgets/app_tabs.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/info_row.dart';
import 'package:borsalig_mobile/widgets/permission_gate.dart';
import 'package:borsalig_mobile/widgets/rank_row.dart';
import 'package:borsalig_mobile/widgets/refresh_bar.dart';
import 'package:borsalig_mobile/widgets/skeleton_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/fake_settings_storage.dart';
import '../../support/pump_app.dart';
import '../../support/pump_session.dart';
import '../../support/test_league_data.dart';
import '../../support/test_portfolio_data.dart';
import '../../support/test_users.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');
const _calculating = 'Lig bitti. Sonuçlar hesaplanıyor';
const _final = 'Sıralama bitiş anındaki değerlerle sabitlendi.';
final _leftAt = DateTime(2027, 1, 5, 12);

void main() {
  late FakeBackend backend;
  late FakeAuthRepository auth;

  setUp(() {
    backend = FakeBackend();
    backend.portfolios.portfolios = [personal, campusLeague];
  });

  Future<ProviderContainer> open(
    WidgetTester tester,
    League shown, {
    User user = investor,
    bool developerMode = false,
    Size size = normalPhone,
  }) async {
    backend.leagues.leagues = [shown];
    auth = FakeAuthRepository(user: user);
    final container = await pumpSession(
      tester,
      auth,
      savedToken: 'token-1',
      size: size,
      settings: FakeSettingsStorage(
        developerMode: developerMode,
        refreshSeconds: 5,
      ),
      overrides: backend.overrides,
    );
    container.read(routerProvider).go(Routes.league(shown.id));
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> showInfo(WidgetTester tester) => tap(tester, find.text('Bilgi'));

  /// Bir yenileme turu geçer.
  Future<void> nextPoll(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  int selectedTab(WidgetTester tester) =>
      tester.widget<AppTabs>(find.byType(AppTabs)).selected;

  List<(int, String)> rows(WidgetTester tester) => [
    for (final row in tester.widgetList<RankRow>(find.byType(RankRow)))
      (row.rank, row.name),
  ];

  String infoOf(WidgetTester tester, String label) => tester
      .widgetList<InfoRow>(find.byType(InfoRow))
      .firstWhere((row) => row.label == label)
      .value;

  group('Sıralama', () {
    testWidgets('FR-LGE-12 süren ligde sıralama açılır, kendi satırı id ile '
        'bulunur', (tester) async {
      // Aynı adlı iki üye: kendi satırı addan bulunsaydı ikisi de boyanırdı.
      backend.leagues.ranking = [
        rank(1, userId: 40, name: investor.displayName),
        rank(2, userId: investor.id, name: investor.displayName),
      ];
      await open(tester, league(campusId, status: 'ACTIVE'));
      expect(selectedTab(tester), 0);
      expect(
        [
          for (final row in tester.widgetList<RankRow>(find.byType(RankRow)))
            (row.isMe, row.medal),
        ],
        [(false, true), (true, true)],
      );
      final bar = tester.widget<AppTopBar>(find.byType(AppTopBar));
      expect((bar.title, bar.subtitle), ('Kampüs Ligi', 'Devam ediyor'));
    });

    testWidgets('INV-05 satırlar backend\'in sırasıyla çizilir, yeniden '
        'dizilmez', (tester) async {
      backend.leagues.ranking = [
        rank(2, name: 'İkinci', totalValue: 5),
        rank(3, name: 'Üçüncü', totalValue: 900),
        rank(1, name: 'Birinci', totalValue: 1),
      ];
      await open(tester, league(campusId, status: 'ACTIVE'));
      expect(rows(tester), [(2, 'İkinci'), (3, 'Üçüncü'), (1, 'Birinci')]);
    });

    testWidgets('INV-03 toplamla uyuşmayan değerler olduğu gibi yazılır', (
      tester,
    ) async {
      backend.leagues.ranking = [
        rank(1, name: 'Elif', totalValue: 90000, profitLoss: 777.77),
      ];
      await open(tester, league(campusId, status: 'ACTIVE'));
      expect(find.text('90.000,00 ₺'), findsOneWidget);
      expect(find.text('+777,77 ₺'), findsOneWidget);
    });

    testWidgets('FR-LGE-12 satıra dokununca sayfa açılmaz', (tester) async {
      final container = await open(tester, league(campusId, status: 'ACTIVE'));
      await tester.tap(find.byType(RankRow).first);
      await tester.pumpAndSettle();
      expect(
        container.read(routerProvider).state.uri.path,
        Routes.league(campusId),
      );
    });

    testWidgets('FR-LGE-13 süren ligin sıralaması aralıkla yenilenir', (
      tester,
    ) async {
      await open(tester, league(campusId, status: 'ACTIVE'));
      backend.leagues.ranking = [rank(1, name: 'Yeni lider')];
      await nextPoll(tester);
      expect(rows(tester), [(1, 'Yeni lider')]);
    });

    testWidgets('FR-LGE-13 yenileme hata alırsa son sıralama kalır', (
      tester,
    ) async {
      await open(tester, league(campusId, status: 'ACTIVE'));
      backend.leagues.error = _offline;
      await nextPoll(tester);
      expect(find.text('Sıralama güncellenemiyor'), findsOneWidget);
      expect(rows(tester), hasLength(4));
      backend.leagues.error = null;
      await nextPoll(tester);
      expect(find.byType(StaleBar), findsNothing);
    });

    testWidgets('FR-LGE-14 başlamamış ligde Bilgi açılır, sıralama katılım '
        'sırasınadır', (tester) async {
      await open(tester, league(campusId));
      expect(selectedTab(tester), 1);
      await tap(tester, find.text('Sıralama'));
      expect(
        find.text('Lig henüz başlamadı, sıralama katılım sırasına göre'),
        findsOneWidget,
      );
      expect(rows(tester), hasLength(4));
    });
  });

  group('Biten lig', () {
    testWidgets('FR-LGE-16 bitmiş lig açılınca kazanan hemen görünür', (
      tester,
    ) async {
      await open(tester, league(campusId, status: 'FINISHED'));
      expect(selectedTab(tester), 0);
      expect(find.text('Kazanan'), findsOneWidget);
      expect(find.text('Zeynep Arslan'), findsNWidgets(2));
      expect(find.text(_final), findsOneWidget);
      expect(find.text('Tebrikler, ligi kazandın!'), findsNothing);
      expect(find.text(_calculating), findsNothing);
    });

    testWidgets('FR-LGE-16 ekran açıkken biten ligde önce hesaplanıyor, sonra '
        'kazanan görünür ve istek durur', (tester) async {
      await open(tester, league(campusId, status: 'ACTIVE'));
      backend.leagues.replace(league(campusId, status: 'FINISHED'));
      await nextPoll(tester);
      expect(find.text(_calculating), findsOneWidget);
      expect(find.text('Kazanan'), findsNothing);
      expect(find.text('Bitti'), findsOneWidget);

      backend.leagues.ranking = [
        rank(1, userId: investor.id, name: investor.displayName),
      ];
      for (var i = 0; i < 3; i++) {
        await nextPoll(tester);
      }
      expect(find.text(_calculating), findsNothing);
      expect(find.text('Kazanan'), findsOneWidget);
      expect(find.text('Tebrikler, ligi kazandın!'), findsOneWidget);
      expect(find.text(_final), findsOneWidget);

      final requests = backend.leagues.detailRequests.length;
      await tester.pump(const Duration(minutes: 5));
      expect(backend.leagues.detailRequests, hasLength(requests));
    });

    testWidgets('INV-06 biten ligin sonucu kendiliğinden yeniden '
        'okunmaz', (tester) async {
      await open(tester, league(campusId, status: 'FINISHED'));
      backend.leagues.ranking = [rank(1, name: 'Değişen')];
      await tester.pump(const Duration(minutes: 5));
      await tester.pumpAndSettle();
      expect(rows(tester).first, (1, 'Zeynep Arslan'));
    });
  });

  group('Bilgi', () {
    testWidgets('FR-LGE-11 bilgi satırları ve üyeler', (tester) async {
      await open(tester, league(campusId));
      expect(infoOf(tester, 'Başlangıç'), '04.01.2027 10:00');
      expect(infoOf(tester, 'Bitiş'), '29.01.2027 18:00');
      expect(infoOf(tester, 'Başlangıç bakiyesi'), '100.000,00 ₺');
      expect(infoOf(tester, 'İzinli piyasalar'), 'BIST, CRYPTO');
      expect(infoOf(tester, 'Kurucu'), 'Zeynep Arslan');
      expect(find.text('Üyeler (3)'), findsOneWidget);
      expect(find.text('Mert Yıldız'), findsOneWidget);
    });

    testWidgets('FR-LGE-11 davet kodu kopyalanır, başlamamış ligde en '
        'üsttedir', (tester) async {
      String? copied;
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await open(tester, league(campusId));
      expect(
        tester.getTopLeft(find.text('KMP7X4QA')).dy,
        lessThan(tester.getTopLeft(find.byType(InfoRow).first).dy),
      );
      await tap(tester, find.text('Kopyala'));
      expect(copied, 'KMP7X4QA');
      expect(find.text('Kod kopyalandı'), findsOneWidget);
    });

    testWidgets('FR-LGE-11 kod gelmeyen kullanıcıda bölüm yoktur', (
      tester,
    ) async {
      await open(tester, league(campusId, role: null, status: 'ACTIVE'));
      await showInfo(tester);
      expect(find.text('Davet kodu'), findsNothing);
      expect(find.text('Kopyala'), findsNothing);
      expect(find.text('Ligden ayrıl'), findsNothing);
      expect(find.byType(InfoRow), findsNWidgets(5));
    });

    testWidgets('FR-LGE-11 silinmiş ligde Ligler açılır', (tester) async {
      await open(tester, league(campusId));
      backend.leagues.leagues = [];
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();
      expect(find.text('Lig bulunamadı'), findsOneWidget);
      expect(find.byType(LeagueDetailScreen), findsNothing);
      expect(find.byType(LeaguesScreen), findsOneWidget);
    });

    testWidgets('FR-LGE-11 olmayan ligin adresi Ligler\'e döner', (
      tester,
    ) async {
      final container = await open(tester, league(campusId));
      container.read(routerProvider).go('/leagues/abc');
      await tester.pumpAndSettle();
      expect(backend.leagues.detailRequests.last, 0);
      expect(find.text('Lig bulunamadı'), findsOneWidget);
      expect(find.byType(LeaguesScreen), findsOneWidget);
    });

    testWidgets('FR-LGE-23 "Portföyüm" bu ligin portföyünü seçili açar', (
      tester,
    ) async {
      final container = await open(
        tester,
        league(campusId, status: 'ACTIVE', leftAt: _leftAt),
      );
      await showInfo(tester);
      await tap(tester, find.text('Portföyüm'));
      expect(find.byType(PortfolioScreen), findsOneWidget);
      expect(container.read(selectedPortfolioProvider)?.id, campusLeague.id);
    });

    testWidgets('FR-PRT-08 portföyü olmayanda ve İzleyicide "Portföyüm" '
        'yoktur', (tester) async {
      backend.portfolios.portfolios = [personal];
      await open(tester, league(campusId, role: null));
      expect(find.text('Portföyüm'), findsNothing);

      backend.portfolios
        ..portfolios = [personal, campusLeague]
        ..listRequests = 0;
      await open(tester, league(campusId, role: null), user: viewer);
      expect(find.text('Portföyüm'), findsNothing);
      expect(backend.portfolios.listRequests, 0);
    });
  });

  group('Butonlar', () {
    // Rol, durum, ayrıldı mı → kurucu butonları, "Ligden ayrıl".
    for (final (role, status, leftAt, canManage, canLeave) in [
      ('OWNER', 'PENDING', null, true, false),
      ('OWNER', 'ACTIVE', null, false, false),
      ('OWNER', 'FINISHED', null, false, false),
      ('MEMBER', 'PENDING', null, false, true),
      ('MEMBER', 'ACTIVE', null, false, true),
      ('MEMBER', 'FINISHED', null, false, false),
      ('MEMBER', 'ACTIVE', _leftAt, false, false),
      (null, 'PENDING', null, false, false),
      ('OWNER', 'PAUSED', null, false, false),
    ]) {
      testWidgets('FR-LGE-08 ${role ?? 'üye değil'}, $status'
          '${leftAt == null ? '' : ', ayrılmış'}: görünen butonlar', (
        tester,
      ) async {
        await open(
          tester,
          league(campusId, role: role, status: status, leftAt: leftAt),
        );
        await showInfo(tester);
        final manage = canManage ? findsOneWidget : findsNothing;
        expect(find.text('Düzenle'), manage);
        expect(find.text('Ligi sil'), manage);
        expect(find.text('Çıkar'), manage);
        expect(find.byType(ActionBar), manage);
        expect(find.text('Ligden ayrılmak için ligi silmelisin'), manage);
        expect(
          find.text('Ligden ayrıl'),
          canLeave ? findsOneWidget : findsNothing,
        );
      });
    }

    testWidgets('FR-LGE-08 ekran açıkken başlayan ligde yönetim butonları '
        'kalkar', (tester) async {
      await open(tester, league(campusId, role: 'OWNER'));
      expect(find.text('Düzenle'), findsOneWidget);
      backend.leagues.replace(
        league(campusId, role: 'OWNER', status: 'ACTIVE'),
      );
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();
      expect(find.text('Düzenle'), findsNothing);
      expect(find.text('Çıkar'), findsNothing);
      expect(find.text('Devam ediyor'), findsOneWidget);
      expect(selectedTab(tester), 1, reason: 'sekme değişmez');
    });

    testWidgets('FR-LGE-07 "Düzenle" formu açar', (tester) async {
      await open(tester, league(campusId, role: 'OWNER'));
      await tap(tester, find.text('Düzenle'));
      final form = tester.widget<LeagueFormScreen>(
        find.byType(LeagueFormScreen),
      );
      expect(form.leagueId, campusId);
    });

    testWidgets('FR-LGE-09 üye çıkarılınca kod ve üyeler yenilenir', (
      tester,
    ) async {
      await open(tester, league(campusId, role: 'OWNER'));
      await tap(tester, find.text('Çıkar'));
      await tap(tester, find.text('Üyeyi çıkar'));
      expect(backend.leagues.removed, [(campusId, 15)]);
      expect(find.text('Üye çıkarıldı'), findsOneWidget);
      expect(find.text('YENI2345'), findsOneWidget);
      expect(find.text('Üyeler (1)'), findsOneWidget);
    });

    testWidgets('FR-LGE-09 çıkarılan üyede kod ve "Ligden ayrıl" kalkar, lig '
        'okunmaya devam eder', (tester) async {
      await open(tester, league(campusId));
      expect(find.text('KMP7X4QA'), findsOneWidget);
      backend.leagues.replace(league(campusId, role: null));
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();
      expect(find.text('KMP7X4QA'), findsNothing);
      expect(find.text('Ligden ayrıl'), findsNothing);
      expect(find.byType(LeagueDetailScreen), findsOneWidget);
    });

    testWidgets('FR-LGE-21 silme onayı, sonra Ligler', (tester) async {
      await open(tester, league(campusId, role: 'OWNER'));
      await tap(tester, find.text('Ligi sil'));
      expect(find.text('Lig silinsin mi?'), findsOneWidget);
      expect(
        find.text(
          'Lig, bütün üyelikler ve lig portföyleri silinir. '
          'Bu işlem geri alınamaz.',
        ),
        findsOneWidget,
      );
      await tap(tester, find.text('Vazgeç'));
      expect(backend.leagues.deleted, isEmpty);

      await tap(tester, find.text('Ligi sil'));
      final before = backend.leagues.detailRequests.length;
      await tap(tester, find.widgetWithText(FilledButton, 'Ligi sil'));
      expect(backend.leagues.deleted, [campusId]);
      expect(find.text('Lig silindi'), findsOneWidget);
      expect(find.byType(LeaguesScreen), findsOneWidget);
      expect(find.text('Henüz bir lige üye değilsin'), findsOneWidget);
      expect(backend.leagues.detailRequests, hasLength(before));
    });

    testWidgets('FR-LGE-21 lig bu arada başladıysa mesaj görünür, detay '
        'yenilenir', (tester) async {
      await open(tester, league(campusId, role: 'OWNER'));
      const message = 'Lig başladı, silinemez';
      backend.leagues
        ..writeError = const ApiException(status: 422, message: message)
        ..replace(league(campusId, role: 'OWNER', status: 'ACTIVE'));
      await tap(tester, find.text('Ligi sil'));
      await tap(tester, find.widgetWithText(FilledButton, 'Ligi sil'));
      expect(find.widgetWithText(SnackBar, message), findsOneWidget);
      expect(find.byType(LeagueDetailScreen), findsOneWidget);
      expect(find.text('Ligi sil'), findsNothing);
    });

    testWidgets('FR-LGE-22 başlamamış ligden ayrılınca Ligler açılır', (
      tester,
    ) async {
      await open(tester, league(campusId));
      await tap(tester, find.text('Ligden ayrıl'));
      expect(find.text('Ligden ayrılmak istiyor musun?'), findsOneWidget);
      expect(
        find.text('Üyeliğin ve bu ligdeki portföyün silinir.'),
        findsOneWidget,
      );
      await tap(tester, find.widgetWithText(FilledButton, 'Ligden ayrıl'));
      expect(backend.leagues.left, [campusId]);
      expect(find.text('Ligden ayrıldın'), findsOneWidget);
      expect(find.byType(LeaguesScreen), findsOneWidget);
    });

    testWidgets('FR-LGE-23 süren ligden ayrılınca lig açık kalır, portföy ve '
        'emirler yenilenir', (tester) async {
      final container = await open(tester, league(campusId, status: 'ACTIVE'));
      container
        ..listen(portfolioProvider(21), (_, _) {})
        ..listen(ordersProvider((portfolioId: 21, status: null)), (_, _) {});
      await showInfo(tester);
      final orders = backend.orders.listRequests.length;
      await tap(tester, find.text('Ligden ayrıl'));
      expect(
        find.text(
          'Sıralamadan çıkarsın, bekleyen emirlerin iptal edilir ve tekrar '
          'katılamazsın. Portföyün silinmez, okuyabilirsin.',
        ),
        findsOneWidget,
      );
      await tap(tester, find.widgetWithText(FilledButton, 'Ligden ayrıl'));
      expect(find.text('Devam ediyor · Ayrıldın'), findsOneWidget);
      expect(find.text('Ligden ayrıl'), findsNothing);
      expect(find.text('Davet kodu'), findsNothing);
      expect(find.text('Portföyüm'), findsOneWidget);
      expect(backend.orders.listRequests, hasLength(orders + 1));
    });

    testWidgets('FR-LGE-24 bitmiş ligde ret mesajı SnackBar\'dadır', (
      tester,
    ) async {
      await open(tester, league(campusId, status: 'ACTIVE'));
      await showInfo(tester);
      const message = 'Lig bitti, ayrılınamaz';
      backend.leagues.writeError = const ApiException(
        status: 422,
        message: message,
      );
      await tap(tester, find.text('Ligden ayrıl'));
      await tap(tester, find.widgetWithText(FilledButton, 'Ligden ayrıl'));
      expect(find.widgetWithText(SnackBar, message), findsOneWidget);
    });

    testWidgets('FR-MOB-05 LEAGUE_CREATE kalkınca "Düzenle" ve "Çıkar" '
        'kaybolur', (tester) async {
      final container = await open(tester, league(campusId, role: 'OWNER'));
      auth.user = User(
        id: investor.id,
        email: investor.email,
        displayName: investor.displayName,
        roleCode: investor.roleCode,
        permissions: {...investor.permissions}..remove('LEAGUE_CREATE'),
      );
      await refreshPermissions(tester, container);
      expect(find.byType(LeagueDetailScreen), findsOneWidget);
      expect(find.text('Düzenle'), findsNothing);
      expect(find.text('Çıkar'), findsNothing);
    });

    testWidgets('FR-MOB-13 geliştirici modunda yetkisiz buton işaretlidir, '
        '403 mesajı tekrar yazılmaz', (tester) async {
      await open(
        tester,
        league(campusId, role: 'MEMBER'),
        user: viewer,
        developerMode: true,
      );
      expect(find.text('Düzenle'), findsNothing, reason: 'ek koşul kalır');
      expect(find.byType(DeveloperTag), findsOneWidget);
      backend.leagues.writeError = const ApiException(
        status: 403,
        message: 'Bu işlem için yetkiniz yok',
        handledBySession: true,
      );
      await tap(tester, find.text('Ligden ayrıl'));
      await tap(tester, find.widgetWithText(FilledButton, 'Ligden ayrıl'));
      expect(backend.leagues.left, [campusId], reason: 'istek gider');
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  testWidgets('NFR-MOB-02 yüklenirken iskelet, hatada Tekrar dene', (
    tester,
  ) async {
    final gate = backend.leagues.gate = Completer<void>();
    backend.leagues.error = _offline;
    await open(tester, league(campusId, status: 'ACTIVE'));
    expect(find.byType(SkeletonRow), findsWidgets);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(ErrorView), findsOneWidget);
    backend.leagues.error = null;
    await tap(tester, find.text('Tekrar dene'));
    expect(rows(tester), hasLength(4));
  });

  testWidgets('NFR-MOB-01 yatay telefonda alt çubuk içerikle kayar', (
    tester,
  ) async {
    await open(tester, league(campusId, role: 'OWNER'), size: landscapePhone);
    expect(find.text('Düzenle').hitTestable(), findsNothing);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(find.text('Düzenle').hitTestable(), findsOneWidget);
  });
}
