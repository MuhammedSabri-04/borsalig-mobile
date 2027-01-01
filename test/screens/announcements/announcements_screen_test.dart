// P10 – Duyurular ve duyuru detayı testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/screens/announcements/announcement_screen.dart';
import 'package:borsalig_mobile/screens/announcements/announcements_screen.dart';
import 'package:borsalig_mobile/widgets/announcement_row.dart';
import 'package:borsalig_mobile/widgets/refresh_bar.dart';
import 'package:borsalig_mobile/widgets/skeleton_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_announcement_repository.dart';
import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/pump_session.dart';
import '../../support/test_users.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');

void main() {
  late FakeBackend backend;
  late ProviderContainer container;

  setUp(() => backend = FakeBackend());

  Future<void> open(WidgetTester tester) async {
    container = await pumpSession(
      tester,
      FakeAuthRepository(user: viewer),
      savedToken: 'token-1',
      overrides: backend.overrides,
    );
    // Ana sayfanın isteği sayılmaz.
    backend.announcements.listRequests.clear();
    unawaited(container.read(routerProvider).push(Routes.announcements));
    await tester.pumpAndSettle();
  }

  Future<void> pullDown(WidgetTester tester) async {
    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, 300),
      1000,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('FR-ANN-01 yeniden eskiye liste, satırda yazan ve zaman', (
    tester,
  ) async {
    backend.announcements.announcements = [
      announcement(2, title: 'Yeni', updatedAt: DateTime(2026, 12, 25)),
      announcement(1, title: 'Eski'),
    ];
    await open(tester);
    final rows = tester.widgetList<AnnouncementRow>(
      find.byType(AnnouncementRow),
    );
    expect([for (final row in rows) row.announcement.title], ['Yeni', 'Eski']);
    expect(
      find.text('Barış Güneş, 24.12.2026 09:40, düzenlendi'),
      findsOneWidget,
    );
    expect(find.text('Barış Güneş, 24.12.2026 09:40'), findsOneWidget);
  });

  testWidgets('FR-MOB-14 kaydırınca ikinci sayfa yüklenir', (tester) async {
    backend.announcements.announcements = manyAnnouncements(25);
    await open(tester);
    expect(backend.announcements.listRequests, [(page: 0, size: 20)]);
    await tester.scrollUntilVisible(
      find.text('Duyuru 1'),
      400,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(backend.announcements.listRequests, [
      (page: 0, size: 20),
      (page: 1, size: 20),
    ]);
  });

  testWidgets('NFR-MOB-02 yükleme, hata, "Tekrar dene" ve boş durum', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Henüz duyuru yok'), findsOneWidget);

    backend.announcements.error = _offline;
    await open(tester);
    expect(find.text('Sunucuya ulaşılamadı'), findsOneWidget);

    backend.announcements
      ..error = null
      ..announcements = manyAnnouncements(2);
    final gate = backend.announcements.gate = Completer<void>();
    await tester.tap(find.text('Tekrar dene'));
    await tester.pump();
    expect(find.byType(SkeletonRow), findsWidgets);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(AnnouncementRow), findsNWidgets(2));
  });

  testWidgets('NFR-MOB-02 yenileme hatasında satırlar kalır', (tester) async {
    backend.announcements.announcements = manyAnnouncements(2);
    await open(tester);
    backend.announcements.error = _offline;
    await pullDown(tester);
    expect(find.text('Duyurular güncellenemiyor'), findsOneWidget);
    expect(find.byType(AnnouncementRow), findsNWidgets(2));

    backend.announcements
      ..error = null
      ..announcements = manyAnnouncements(3);
    await pullDown(tester);
    expect(find.byType(StaleBar), findsNothing);
    expect(find.byType(AnnouncementRow), findsNWidgets(3));
  });

  testWidgets('FR-ANN-01 detayda metnin tamamı ve satır sonları, istek yok', (
    tester,
  ) async {
    const body = 'Birinci satır\nİkinci satır\n\nDördüncü satır\nBeşinci';
    backend.announcements.announcements = [
      announcement(
        1,
        title: 'Bakım',
        body: body,
        updatedAt: DateTime(2026, 12, 25),
      ),
    ];
    await open(tester);
    await tester.tap(find.text('Bakım'));
    await tester.pumpAndSettle();
    final screen = find.byType(AnnouncementScreen);
    Finder inDetail(String text) =>
        find.descendant(of: screen, matching: find.text(text));
    expect(inDetail('Bakım'), findsOneWidget);
    expect(
      inDetail('Barış Güneş, 24.12.2026 09:40, düzenlendi'),
      findsOneWidget,
    );
    expect(tester.widget<Text>(inDetail(body)).maxLines, isNull);
    expect(backend.announcements.listRequests, hasLength(1));

    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    expect(find.byType(AnnouncementsScreen), findsOneWidget);
  });

  testWidgets('FR-ANN-01 kayıtsız açılan detay Duyurular\'a döner', (
    tester,
  ) async {
    await open(tester);
    container.read(routerProvider).go(Routes.announcement);
    await tester.pumpAndSettle();
    expect(find.byType(AnnouncementScreen), findsNothing);
    expect(find.byType(AnnouncementsScreen), findsOneWidget);
  });
}
