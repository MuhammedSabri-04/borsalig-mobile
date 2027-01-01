// P09 – Bildirimler ekranı testleri, P09B – silme
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/screens/alerts/alerts_screen.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/screens/leagues/leagues_screen.dart';
import 'package:borsalig_mobile/screens/notifications/notification_row.dart';
import 'package:borsalig_mobile/screens/notifications/notifications_screen.dart';
import 'package:borsalig_mobile/screens/trading/orders_screen.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/refresh_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/fake_alert_repository.dart';
import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/fake_notification_repository.dart';
import '../../support/fake_settings_storage.dart';
import '../../support/pump_session.dart';
import '../../support/test_users.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');
const _noAnswer = 'Sunucudan cevap gelmedi. İşlem yapılmış olabilir.';
const _forbidden = ApiException(
  status: 403,
  message: 'Bu işlem için yetkiniz yok',
  handledBySession: true,
);

const _alertBody =
    'BTC 96.000,00 TL hedefinize ulaştı. Şu anki fiyat: 96.420,00 TL';

void main() {
  late FakeBackend backend;
  late FakeNotificationRepository repository;
  late GoRouter router;

  setUp(() {
    backend = FakeBackend();
    repository = FakeNotificationRepository(
      notifications: [
        notification(5, createdAt: DateTime(2026, 12, 24, 14, 12)),
        notification(
          4,
          type: 'ORDER_FILLED',
          title: 'Emriniz gerçekleşti',
          body: 'THYAO: 10 adet alış, 100,50 TL fiyattan',
          createdAt: DateTime(2026, 12, 24, 0, 5),
        ),
        notification(
          3,
          type: 'ORDER_REJECTED',
          title: 'Emriniz reddedildi',
          body: 'THYAO: 10 adet alış. Yetersiz bakiye',
          createdAt: DateTime(2026, 12, 23, 23, 55),
        ),
        notification(
          2,
          type: 'LEAGUE_FINISHED',
          title: 'Lig bitti',
          body: 'Kampüs Ligi ligi bitti. Kazanan: Elif Demir',
          isRead: true,
          createdAt: DateTime(2026, 12, 23, 18),
        ),
      ],
    );
  });

  Future<void> open(
    WidgetTester tester, {
    User user = investor,
    bool developerMode = false,
    bool settle = true,
  }) async {
    final container = await pumpSession(
      tester,
      FakeAuthRepository(user: user),
      savedToken: 'token-1',
      settings: FakeSettingsStorage(developerMode: developerMode),
      notifications: repository,
      overrides: backend.overrides,
    );
    router = container.read(routerProvider);
    unawaited(router.push(Routes.notifications));
    settle ? await tester.pumpAndSettle() : await tester.pump();
    await tester.pump();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder row(int id) => find.byKey(ValueKey(id));
  Finder inRow(int id, Finder matching) =>
      find.descendant(of: row(id), matching: matching);

  /// Türün simgesi ve satırın dokunma alanı. Menünün kendi simgesi ve alanı
  /// onlardan sonra gelir.
  Finder iconOf(int id) => inRow(id, find.byType(Icon)).first;
  Finder contentOf(int id) => inRow(id, find.byType(InkWell)).first;

  List<int> ids(WidgetTester tester) => [
    for (final item in tester.widgetList<NotificationRow>(
      find.byType(NotificationRow),
    ))
      item.notification.id,
  ];

  bool isRead(WidgetTester tester, int id) =>
      tester.widget<NotificationRow>(row(id)).notification.isRead;

  testWidgets('FR-NTF-01 satırda başlık, metin ve saat vardır, okunmamış kalın '
      've noktalıdır', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    expect(ids(tester), [5, 4, 3, 2], reason: 'sıra backend\'indir');
    expect(inRow(5, find.text('24.12 14:12')), findsOneWidget);

    FontWeight? weightOf(int id, String title) =>
        tester.widget<Text>(inRow(id, find.text(title))).style!.fontWeight;
    expect(weightOf(5, 'Fiyat alarmı: BTC'), FontWeight.w700);
    expect(weightOf(2, 'Lig bitti'), FontWeight.w400);

    final unread = tester.getSemantics(contentOf(5)).label;
    final read = tester.getSemantics(contentOf(2)).label;
    expect(unread, contains('okunmamış'));
    expect(unread, contains(_alertBody));
    expect(read, isNot(contains('okunmamış')));
    // Nokta gitse de simge yerinde kalır.
    expect(tester.getRect(iconOf(5)).left, tester.getRect(iconOf(2)).left);
    semantics.dispose();
  });

  testWidgets('FR-NTF-01 gün başlığı günün ilk bildiriminin üstündedir', (
    tester,
  ) async {
    await open(tester);
    final first = find.text('24.12.2026');
    final second = find.text('23.12.2026');
    expect(first, findsOneWidget);
    expect(second, findsOneWidget);
    expect(tester.getRect(first).bottom, lessThan(tester.getRect(row(5)).top));
    expect(
      tester.getRect(second).top,
      greaterThanOrEqualTo(tester.getRect(row(4)).bottom),
    );
    expect(tester.getRect(second).bottom, lessThan(tester.getRect(row(3)).top));
  });

  test('NFR-API-08 günler gelen zamandan ayrılır, dönüştürülmez', () {
    expect(
      firstOfDayIds([
        notification(9, createdAt: DateTime(2027, 1, 1, 0, 0, 1)),
        notification(8, createdAt: DateTime(2026, 12, 31, 23, 59, 59)),
        notification(7, createdAt: DateTime(2026, 12, 31)),
        // Ayın aynı günü, başka ay ve yıl.
        notification(6, createdAt: DateTime(2026, 11, 30)),
        notification(5, createdAt: DateTime(2026, 10, 30)),
        notification(4, createdAt: DateTime(2025, 10, 30)),
      ]),
      {9, 8, 6, 5, 4},
    );
    expect(firstOfDayIds(const []), isEmpty);
  });

  /// Türe özel simge ve ekran okuyucudaki adı.
  Future<void> expectIcon(
    WidgetTester tester,
    int id,
    IconData icon,
    String label, [
    Color Function(AppColors colors)? color,
  ]) async {
    final widget = tester.widget<Icon>(iconOf(id));
    expect((widget.icon, widget.semanticLabel), (icon, label));
    final context = tester.element(row(id));
    expect(
      widget.color,
      color?.call(AppColors.of(context)) ??
          Theme.of(context).colorScheme.onSurfaceVariant,
    );
  }

  testWidgets('FR-NTF-05 lig bitişi ve alarm simgeleriyle, backend metni '
      'aynen görünür', (tester) async {
    await open(tester);
    await expectIcon(tester, 5, Icons.notifications_outlined, 'Fiyat alarmı');
    await expectIcon(tester, 2, Icons.emoji_events_outlined, 'Lig bitti');
    expect(inRow(5, find.text('Fiyat alarmı: BTC')), findsOneWidget);
    expect(inRow(5, find.text(_alertBody)), findsOneWidget);
    expect(
      inRow(2, find.text('Kampüs Ligi ligi bitti. Kazanan: Elif Demir')),
      findsOneWidget,
    );
  });

  testWidgets('FR-NTF-06 emir bildirimleri simgeleriyle, "siz" dilinde '
      'görünür', (tester) async {
    await open(tester);
    await expectIcon(
      tester,
      4,
      Icons.check_circle_outline,
      'Emir gerçekleşti',
      (colors) => colors.profit,
    );
    await expectIcon(
      tester,
      3,
      Icons.error_outline,
      'Emir reddedildi',
      (colors) => colors.loss,
    );
    expect(inRow(4, find.text('Emriniz gerçekleşti')), findsOneWidget);
    expect(
      inRow(3, find.text('THYAO: 10 adet alış. Yetersiz bakiye')),
      findsOneWidget,
    );
  });

  testWidgets('FR-NTF-02 her tür kendi ekranını açar, dönünce satır '
      'okunmuştur', (tester) async {
    await open(tester);
    for (final (id, screen, unread) in [
      (5, AlertsScreen, 2),
      (4, OrdersScreen, 1),
      (3, OrdersScreen, 0),
    ]) {
      await tap(tester, row(id));
      expect(find.byType(screen), findsOneWidget, reason: '$id');
      await tap(tester, find.byTooltip('Geri'));
      expect(find.byType(NotificationsScreen), findsOneWidget);
      expect(isRead(tester, id), isTrue, reason: '$id');
      expect(
        find.text('$unread okunmamış'),
        unread == 0 ? findsNothing : findsOneWidget,
      );
    }
    expect(repository.readIds, [5, 4, 3]);
    expect(repository.listRequests, hasLength(1), reason: 'yerinde değişir');

    // Lig sekmedir: bildirimlerin üstüne değil, sekme olarak açılır.
    await tap(tester, row(2));
    expect(find.byType(LeaguesScreen), findsOneWidget);
    expect(find.byType(NotificationsScreen, skipOffstage: false), findsNothing);
    expect(repository.readIds, [5, 4, 3], reason: 'okunmuşta istek yok');
  });

  testWidgets('FR-NTF-02 okunmuş bildirim de ekranını açar', (tester) async {
    repository.notifications = [notification(5, isRead: true)];
    await open(tester);
    await tap(tester, row(5));
    expect(find.byType(AlertsScreen), findsOneWidget);
    expect(repository.readIds, isEmpty);
  });

  testWidgets('FR-NTF-02 iki kez basınca tek istek gider, tek sayfa '
      'açılır', (tester) async {
    await open(tester);
    await tester.tap(row(5));
    await tester.tap(row(5));
    await tester.pumpAndSettle();
    expect(find.byType(AlertsScreen, skipOffstage: false), findsOneWidget);
    expect(repository.readIds, [5]);

    // Dönünce satır yine açılabilir.
    await tap(tester, find.byTooltip('Geri'));
    await tap(tester, row(5));
    expect(find.byType(AlertsScreen), findsOneWidget);
  });

  testWidgets('FR-NTF-02 sayfa cevap beklemeden açılır, rozet cevapla '
      'yenilenir', (tester) async {
    await open(tester);
    final gate = repository.gate = Completer<void>();
    await tap(tester, row(5));
    expect(find.byType(AlertsScreen), findsOneWidget);
    expect(find.byTooltip('Bildirimler, 3 okunmamış'), findsOneWidget);
    repository.gate = null;
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byTooltip('Bildirimler, 2 okunmamış'), findsOneWidget);

    await tap(tester, find.byTooltip('Geri'));
    expect(isRead(tester, 5), isTrue);
  });

  testWidgets('FR-NTF-02 istek sürerken sekmeye geçilince hata oluşmaz, rozet '
      'yenilenir', (tester) async {
    repository.notifications = [notification(2, type: 'LEAGUE_FINISHED')];
    await open(tester);
    final gate = repository.gate = Completer<void>();
    await tap(tester, row(2));
    expect(find.byType(LeaguesScreen), findsOneWidget);
    expect(find.byTooltip('Bildirimler, 1 okunmamış'), findsOneWidget);
    repository.gate = null;
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byTooltip('Bildirimler'), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(repository.listRequests, hasLength(1), reason: 'kapalı liste');
  });

  testWidgets('FR-NTF-02 okundu yapma hatasında mesaj çıkmaz, satır okunmamış '
      'kalır', (tester) async {
    await open(tester);
    repository.writeError = _offline;
    await tap(tester, row(5));
    expect(find.byType(AlertsScreen), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    await tap(tester, find.byTooltip('Geri'));
    expect(isRead(tester, 5), isFalse);
    expect(find.text('3 okunmamış'), findsOneWidget);
  });

  testWidgets('FR-NTF-02 yetkisi kalmayan kullanıcının bildirimi okunur, sayfa '
      'yerinde kalır', (tester) async {
    for (final developerMode in [false, true]) {
      repository
        ..notifications = [
          notification(5),
          notification(4, type: 'ORDER_FILLED'),
        ]
        ..readIds.clear();
      await open(tester, user: viewer, developerMode: developerMode);
      for (final id in [5, 4]) {
        await tap(tester, row(id));
        expect(find.byType(NotificationsScreen), findsOneWidget);
        expect(isRead(tester, id), isTrue);
      }
      expect(repository.readIds, [5, 4]);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.textContaining('okunmamış'), findsNothing);
    }
  });

  testWidgets('FR-ALR-03 alarm bildirimi, altta açık duran alarm listesini '
      'yeniler', (tester) async {
    backend.alerts.alerts = [alert(1)];
    await open(tester);
    router.go(Routes.alerts);
    await tester.pumpAndSettle();
    expect(find.text('Aktif'), findsOneWidget);
    await tap(tester, find.byTooltip('Bildirimler, 3 okunmamış'));
    expect(find.byType(NotificationsScreen), findsOneWidget);

    // Bu sırada alarm tetiklenir.
    backend.alerts.alerts = [
      alert(1, triggeredAt: DateTime(2026, 12, 24, 14, 12)),
    ];
    await tap(tester, row(5));
    expect(find.byType(AlertsScreen), findsOneWidget);
    expect(find.text('Tetiklendi'), findsOneWidget);
    expect(find.text('Aktif'), findsNothing);
  });

  testWidgets('NFR-API-03 bilinmeyen türe dokununca sadece okundu yapılır', (
    tester,
  ) async {
    repository.notifications = [
      notification(9, type: 'SEASON_STARTED', title: 'Yeni sezon'),
    ];
    await open(tester);
    await expectIcon(tester, 9, Icons.info_outline, 'SEASON_STARTED');
    await tap(tester, row(9));
    expect(find.byType(NotificationsScreen), findsOneWidget);
    expect(isRead(tester, 9), isTrue);
    expect(repository.readIds, [9]);
  });

  testWidgets('FR-NTF-03 "Tümünü okundu yap" listeyi ve rozeti yeniler', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('3 okunmamış'), findsOneWidget);
    await tap(tester, find.text('Tümünü okundu yap'));
    expect(repository.readAllCount, 1);
    for (final id in [5, 4, 3, 2]) {
      expect(isRead(tester, id), isTrue);
    }
    expect(find.text('Tümünü okundu yap'), findsNothing);

    await tap(tester, find.byTooltip('Geri'));
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.byTooltip('Bildirimler'), findsOneWidget);
  });

  testWidgets('FR-NTF-03 istek sürerken buton kilitlidir, hatada mesaj çıkar '
      've liste değişmez', (tester) async {
    await open(tester);
    final gate = repository.gate = Completer<void>();
    repository.writeError = const ApiException(
      status: 500,
      message: 'Beklenmeyen bir hata oluştu',
    );
    await tap(tester, find.text('Tümünü okundu yap'));
    await tap(tester, find.text('Tümünü okundu yap'));
    expect(repository.readAllCount, 1);
    repository.gate = null;
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('Beklenmeyen bir hata oluştu'), findsOneWidget);
    expect(isRead(tester, 5), isFalse);
    expect(repository.listRequests, hasLength(1));

    // Buton yeniden kullanılır. Cevap gelmezse işlem yapılmış olabilir.
    repository.writeError = _offline;
    await tap(tester, find.text('Tümünü okundu yap'));
    expect(repository.readAllCount, 2);
    expect(find.text(_noAnswer), findsOneWidget);
  });

  testWidgets('FR-NTF-03 oturumun gösterdiği hata ekranda yinelenmez', (
    tester,
  ) async {
    await open(tester);
    repository.writeError = _forbidden;
    await tap(tester, find.text('Tümünü okundu yap'));
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('FR-MOB-14 bildirimler sayfa sayfa gelir, gün başlığı sayfa '
      'sınırında yinelenmez', (tester) async {
    repository.notifications = [
      for (var id = 45; id > 0; id--)
        notification(id, createdAt: DateTime(2026, 12, id > 10 ? 24 : 23, 12)),
    ];
    await open(tester);
    expect(repository.listRequests, [(page: 0, size: 20)]);
    var headers = 0;
    final seen = <int>{};
    for (var i = 0; i < 100 && !seen.contains(1); i++) {
      for (final item in tester.widgetList<NotificationRow>(
        find.byType(NotificationRow),
      )) {
        if (!seen.add(item.notification.id)) continue;
        final hasHeader = find
            .descendant(
              of: find
                  .ancestor(
                    of: row(item.notification.id),
                    matching: find.byType(Column),
                  )
                  .first,
              matching: find.textContaining('.12.2026'),
            )
            .evaluate()
            .isNotEmpty;
        if (hasHeader) headers++;
        expect(
          hasHeader,
          item.notification.id == 45 || item.notification.id == 10,
          reason: '${item.notification.id}',
        );
      }
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
      await tester.pumpAndSettle();
    }
    expect(seen, hasLength(45));
    expect(headers, 2);
    expect(
      [for (final request in repository.listRequests) request.page],
      [0, 1, 2],
    );
  });

  testWidgets('FR-NTF-01 aşağı çekince liste ve sayı okunur, liste '
      'kendiliğinden okunmaz', (tester) async {
    await open(tester);
    await tester.pump(const Duration(minutes: 5));
    expect(repository.listRequests, hasLength(1));

    final before = repository.countRequests;
    final gate = repository.gate = Completer<void>();
    await tester.fling(row(5), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Bildirimler yenileniyor'), findsOneWidget);
    gate.complete();
    repository.gate = null;
    await tester.pumpAndSettle();
    expect(find.byType(RefreshBar), findsNothing);
    expect(repository.listRequests, hasLength(2));
    expect(repository.countRequests, before + 1);

    repository.error = _offline;
    await tester.fling(row(5), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Bildirimler güncellenemiyor'), findsOneWidget);
    expect(row(5), findsOneWidget);
  });

  testWidgets('NFR-MOB-02 yükleniyor, hata, "Tekrar dene" ve boş durum', (
    tester,
  ) async {
    final gate = repository.gate = Completer<void>();
    repository
      ..error = _offline
      ..notifications = [];
    await open(tester, settle: false);
    expect(find.byType(LoadingView), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(ErrorView), findsOneWidget);

    repository
      ..gate = null
      ..error = null;
    await tap(tester, find.text('Tekrar dene'));
    expect(find.text('Bildirimin yok'), findsOneWidget);
    expect(find.text('Tümünü okundu yap'), findsNothing);
  });

  Future<void> swipe(WidgetTester tester, int id, [double dx = -600]) async {
    await tester.drag(row(id), Offset(dx, 0));
    await tester.pumpAndSettle();
  }

  Finder menuOf(int id) => inRow(id, find.byIcon(Icons.more_vert));

  Future<void> chooseDelete(WidgetTester tester, int id) async {
    await tap(tester, menuOf(id));
    await tap(tester, find.text('Sil'));
  }

  testWidgets('FR-NTF-07 sola kaydırınca silinir: onay yok, sayfa açılmaz, '
      'okundu isteği gitmez', (tester) async {
    await open(tester);
    await swipe(tester, 5);
    expect(repository.deletedIds, [5]);
    expect(find.byType(AlertDialog), findsNothing);
    expect(ids(tester), [4, 3, 2]);
    expect(find.text('Bildirim silindi'), findsOneWidget);
    expect(find.text('2 okunmamış'), findsOneWidget);
    expect(find.byType(NotificationsScreen), findsOneWidget);
    expect(repository.readIds, isEmpty);
    expect(repository.listRequests, hasLength(1));

    await swipe(tester, 4, 600);
    expect(repository.deletedIds, [5], reason: 'sağa kaydırma silmez');
  });

  testWidgets('FR-NTF-07 menüden de silinir, menü ekran okuyucuda ayrı bir '
      'butondur', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    expect(
      tester.getSemantics(find.byTooltip('Lig bitti seçenekleri')),
      isSemantics(
        isButton: true,
        hasTapAction: true,
        tooltip: 'Lig bitti seçenekleri',
      ),
    );
    expect(
      tester.getSemantics(contentOf(2)).label,
      isNot(contains('seçenekleri')),
    );
    await chooseDelete(tester, 2);
    expect(repository.deletedIds, [2]);
    expect(ids(tester), [5, 4, 3]);
    expect(find.text('3 okunmamış'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('FR-NTF-07 cevap beklerken satır çekili durur, tek istek '
      'gider', (tester) async {
    await open(tester);
    var gate = repository.gate = Completer<void>();
    await swipe(tester, 5);
    expect(find.text('Siliniyor'), findsOneWidget);
    expect(ids(tester), [5, 4, 3, 2], reason: 'satır daha listede');
    await tester.dragFrom(
      tester.getCenter(find.text('Siliniyor')),
      const Offset(-300, 0),
    );
    await tester.pumpAndSettle();
    gate.complete();
    await tester.pumpAndSettle();
    expect(repository.deletedIds, [5]);
    expect(ids(tester), [4, 3, 2]);

    // Menüden silinirken menü kapalıdır, kaydırma da istek göndermez.
    gate = repository.gate = Completer<void>();
    await chooseDelete(tester, 4);
    await tap(tester, menuOf(4));
    expect(find.text('Sil'), findsNothing);
    await swipe(tester, 4);
    gate.complete();
    await tester.pumpAndSettle();
    expect(repository.deletedIds, [5, 4]);
  });

  testWidgets('FR-NTF-07 başka cihazda silinmişse mesaj görünür, satır '
      'kalkar', (tester) async {
    await open(tester);
    repository
      ..notifications = [notification(4), notification(3)]
      ..writeError = const ApiException(
        status: 404,
        message: 'Bildirim bulunamadı',
      );
    await swipe(tester, 5);
    expect(find.text('Bildirim bulunamadı'), findsOneWidget);
    expect(ids(tester), [4, 3, 2]);
    expect(find.text('2 okunmamış'), findsOneWidget);
  });

  testWidgets('FR-NTF-07 hata alan satır yerine döner, yeniden '
      'silinebilir', (tester) async {
    await open(tester);
    final left = tester.getTopLeft(iconOf(5)).dx;
    for (final (error, message) in [
      (
        const ApiException(status: 500, message: 'Beklenmeyen hata'),
        'Beklenmeyen hata',
      ),
      (_offline, _noAnswer),
      (_forbidden, null),
    ]) {
      ScaffoldMessenger.of(tester.element(row(5))).clearSnackBars();
      await tester.pumpAndSettle();
      repository.writeError = error;
      await swipe(tester, 5);
      expect(ids(tester), [5, 4, 3, 2]);
      expect(tester.getTopLeft(iconOf(5)).dx, left);
      message == null
          ? expect(find.byType(SnackBar), findsNothing)
          : expect(find.text(message), findsOneWidget);
    }
    expect(repository.deletedIds, [5, 5, 5], reason: 'kendiliğinden denenmez');

    repository.writeError = null;
    await swipe(tester, 5);
    expect(ids(tester), [4, 3, 2]);
  });

  testWidgets('FR-NTF-07 silme sürerken ekran kapanınca hata oluşmaz, sonuç ve '
      'rozet görünür', (tester) async {
    await open(tester);
    final gate = repository.gate = Completer<void>();
    await swipe(tester, 5);
    await tap(tester, find.byTooltip('Geri'));
    expect(find.byType(DashboardScreen), findsOneWidget);
    repository.gate = null;
    gate.complete();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Bildirim silindi'), findsOneWidget);
    expect(find.byTooltip('Bildirimler, 2 okunmamış'), findsOneWidget);
  });

  testWidgets('FR-NTF-07 günün ilk satırı silinince başlık kalan ilk satıra '
      'geçer, günle birlikte kalkar', (tester) async {
    await open(tester);
    final day = find.text('24.12.2026');
    await swipe(tester, 5);
    expect(day, findsOneWidget);
    expect(tester.getRect(day).bottom, lessThan(tester.getRect(row(4)).top));
    await swipe(tester, 4);
    expect(day, findsNothing);
    expect(find.text('23.12.2026'), findsOneWidget);
  });

  testWidgets('FR-NTF-07 son bildirim silinince liste boştur, üst satır '
      'kalkar', (tester) async {
    repository.notifications = [notification(2, isRead: true)];
    await open(tester);
    await swipe(tester, 2);
    expect(find.text('Bildirimin yok'), findsOneWidget);
    expect(find.text('Hepsini okudun'), findsNothing);
    expect(find.text('Okunmuşları sil'), findsNothing);
  });

  final deleteReadButton = find.widgetWithText(TextButton, 'Okunmuşları sil');

  Future<void> confirmDeleteRead(WidgetTester tester) async {
    await tap(tester, deleteReadButton);
    await tap(tester, find.widgetWithText(FilledButton, 'Okunmuşları sil'));
  }

  testWidgets('FR-NTF-08 butonlar okunmuş ve okunmamış olmasına göre '
      'görünür', (tester) async {
    for (final (read, texts) in [
      (<bool>[false, false], ['2 okunmamış', 'Tümünü okundu yap']),
      ([true, true], ['Hepsini okudun', 'Okunmuşları sil']),
      ([false, true], ['1 okunmamış', 'Tümünü okundu yap', 'Okunmuşları sil']),
    ]) {
      repository.notifications = [
        for (final (index, isRead) in read.indexed)
          notification(9 - index, isRead: isRead),
      ];
      await open(tester);
      for (final text in [
        '2 okunmamış',
        '1 okunmamış',
        'Hepsini okudun',
        'Tümünü okundu yap',
        'Okunmuşları sil',
      ]) {
        expect(
          find.text(text),
          texts.contains(text) ? findsOneWidget : findsNothing,
          reason: '$read: $text',
        );
      }
    }
  });

  testWidgets('FR-NTF-04 sayı okunamamışsa okunmamış bildirim varken "Hepsini '
      'okudun" yazmaz', (tester) async {
    repository.countError = _offline;
    await open(tester);
    expect(find.text('Hepsini okudun'), findsNothing);
    expect(find.textContaining('okunmamış'), findsNothing);
    expect(deleteReadButton, findsOneWidget);
  });

  testWidgets('FR-NTF-08 vazgeçince istek gitmez', (tester) async {
    await open(tester);
    await tap(tester, deleteReadButton);
    expect(find.text('Okunmuş bildirimler silinsin mi?'), findsOneWidget);
    expect(
      find.text(
        'Okunmuş bildirimlerinin hepsi silinir, geri getirilemez. '
        'Okunmamış olanlar kalır.',
      ),
      findsOneWidget,
    );
    await tap(tester, find.text('Vazgeç'));
    expect(repository.deleteReadCount, 0);
    expect(ids(tester), [5, 4, 3, 2]);

    // Onay penceresi açıkken ekran kapanır.
    await tap(tester, deleteReadButton);
    router.go(Routes.dashboard);
    await tester.pumpAndSettle();
    expect(repository.deleteReadCount, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('FR-NTF-08 onaylayınca okunmuşlar gider, okunmamışlar ve rozet '
      'kalır', (tester) async {
    await open(tester);
    final before = repository.countRequests;
    await confirmDeleteRead(tester);
    expect(repository.deleteReadCount, 1);
    expect(repository.deletedIds, isEmpty, reason: 'tek istek');
    expect(ids(tester), [5, 4, 3]);
    expect(find.text('Okunmuş bildirimler silindi'), findsOneWidget);
    expect(deleteReadButton, findsNothing);
    expect(find.text('3 okunmamış'), findsOneWidget);
    expect(repository.countRequests, before + 1);
    await tap(tester, find.byTooltip('Geri'));
    expect(find.byTooltip('Bildirimler, 3 okunmamış'), findsOneWidget);
  });

  testWidgets('FR-NTF-08 toplu işlemler birbirini bekler', (tester) async {
    await open(tester);
    void expectLocked() {
      final buttons = tester.widgetList<TextButton>(find.byType(TextButton));
      expect([for (final button in buttons) button.enabled], [false, false]);
    }

    var gate = repository.gate = Completer<void>();
    await tap(tester, find.text('Tümünü okundu yap'));
    expectLocked();
    await tap(tester, deleteReadButton);
    expect(find.byType(AlertDialog), findsNothing);
    repository.gate = null;
    gate.complete();
    await tester.pumpAndSettle();

    repository.notifications = [notification(9), ...repository.notifications];
    await tester.fling(row(5), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    gate = repository.gate = Completer<void>();
    await confirmDeleteRead(tester);
    expectLocked();
    await tap(tester, find.text('Tümünü okundu yap'));
    await tap(tester, deleteReadButton);
    expect(find.byType(AlertDialog), findsNothing);
    repository.gate = null;
    gate.complete();
    await tester.pumpAndSettle();
    expect((repository.readAllCount, repository.deleteReadCount), (1, 1));
    expect(ids(tester), [9]);
  });

  testWidgets('FR-NTF-08 hatada mesaj çıkar, liste değişmez, buton yeniden '
      'kullanılır', (tester) async {
    await open(tester);
    repository.writeError = _forbidden;
    await confirmDeleteRead(tester);
    expect(find.byType(SnackBar), findsNothing);
    repository.writeError = _offline;
    await confirmDeleteRead(tester);
    expect(find.text(_noAnswer), findsOneWidget);
    expect(ids(tester), [5, 4, 3, 2]);
    repository.writeError = null;
    await confirmDeleteRead(tester);
    expect(ids(tester), [5, 4, 3]);
  });
}
