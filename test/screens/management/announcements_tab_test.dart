// P13 – Piyasa yönetimi: Duyurular sekmesi testleri
import 'dart:async';

import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/screens/announcements/announcement_screen.dart';
import 'package:borsalig_mobile/screens/announcements/announcements_screen.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/screens/management/announcement_form_screen.dart';
import 'package:borsalig_mobile/widgets/announcement_row.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_announcement_repository.dart';
import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/pump_app.dart';
import '../../support/pump_session.dart';
import '../../support/test_users.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');
const _noAnswer = 'Sunucudan cevap gelmedi. İşlem yapılmış olabilir.';

User _withCodes(Set<String> codes) => User(
  id: marketManager.id,
  email: marketManager.email,
  displayName: marketManager.displayName,
  roleCode: marketManager.roleCode,
  permissions: codes,
);

final _editor = _withCodes(const {
  Permissions.announcementCreate,
  Permissions.announcementUpdate,
  Permissions.announcementDelete,
});

void main() {
  late FakeBackend backend;
  late FakeAnnouncementRepository repository;
  late ProviderContainer container;

  setUp(() {
    backend = FakeBackend();
    repository = backend.announcements..announcements = manyAnnouncements(3);
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> open(
    WidgetTester tester, {
    User? user,
    Size size = normalPhone,
  }) async {
    container = await pumpSession(
      tester,
      FakeAuthRepository(user: user ?? _editor),
      savedToken: 'token-1',
      size: size,
      overrides: backend.overrides,
    );
    unawaited(container.read(routerProvider).push(Routes.marketManagement));
    await tester.pumpAndSettle();
    repository.listRequests.clear();
  }

  Finder inRow(int id, String text) =>
      find.descendant(of: find.byKey(ValueKey(id)), matching: find.text(text));
  Finder inDialog(String text) =>
      find.descendant(of: find.byType(AlertDialog), matching: find.text(text));

  List<int> ids(WidgetTester tester) => [
    for (final row in tester.widgetList<AnnouncementRow>(
      find.byType(AnnouncementRow),
    ))
      row.announcement.id,
  ];

  Future<void> delete(WidgetTester tester, int id) async {
    await tap(tester, inRow(id, 'Sil'));
    await tap(tester, inDialog('Duyuruyu sil'));
  }

  testWidgets('FR-ANN-05 satırda "Düzenle" ve "Sil" vardır, dokununca '
      'duyurunun tamamı açılır', (tester) async {
    await open(tester);
    expect(ids(tester), [3, 2, 1]);
    for (final id in [3, 2, 1]) {
      expect(inRow(id, 'Düzenle'), findsOneWidget);
      expect(inRow(id, 'Sil'), findsOneWidget);
    }
    await tap(tester, find.text('Duyuru 2'));
    expect(
      tester
          .widget<AnnouncementScreen>(find.byType(AnnouncementScreen))
          .announcement
          .id,
      2,
    );
  });

  testWidgets('FR-ANN-05 3 Duyurular\'daki satırda buton yoktur', (
    tester,
  ) async {
    await open(tester);
    unawaited(container.read(routerProvider).push(Routes.announcements));
    await tester.pumpAndSettle();
    expect(find.byType(AnnouncementsScreen), findsOneWidget);
    expect(find.text('Düzenle'), findsNothing);
    expect(find.text('Sil'), findsNothing);
  });

  testWidgets('FR-ANN-04 silme onay ister, vazgeçince istek gitmez', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, inRow(2, 'Sil'));
    expect(inDialog('Duyuru silinsin mi?'), findsOneWidget);
    expect(inDialog('Bu işlem geri alınamaz.'), findsOneWidget);
    await tap(tester, inDialog('Vazgeç'));
    expect(repository.deletedIds, isEmpty);
    expect(ids(tester), [3, 2, 1]);
  });

  testWidgets('FR-ANN-04 silinen duyuru listeden ve Ana sayfadan '
      'kalkar', (tester) async {
    await open(tester);
    await delete(tester, 2);
    expect(repository.deletedIds, [2]);
    expect(find.text('Duyuru silindi'), findsOneWidget);
    expect(ids(tester), [3, 1]);

    container.read(routerProvider).pop();
    await tester.pumpAndSettle();
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(ids(tester), [3, 1]);
  });

  testWidgets('FR-ANN-04 silme sürerken satırın butonları kapalıdır, tek '
      'istek gider', (tester) async {
    await open(tester);
    repository.writeGate = Completer();
    await delete(tester, 2);
    TextButton button(int id, String label) => tester.widget(
      find.ancestor(of: inRow(id, label), matching: find.byType(TextButton)),
    );
    expect(button(2, 'Sil').onPressed, isNull);
    expect(button(2, 'Düzenle').onPressed, isNull);
    expect(button(1, 'Sil').onPressed, isNotNull);
    repository.writeGate!.complete();
    await tester.pumpAndSettle();
    expect(repository.deletedIds, [2]);
  });

  testWidgets('FR-ANN-04 başkasının sildiği duyuruda mesaj görünür, satır '
      'kalkar', (tester) async {
    await open(tester);
    repository.writeError = announcementNotFound;
    await delete(tester, 2);
    expect(find.text(announcementNotFound.message), findsOneWidget);
    expect(ids(tester), [3, 1]);
  });

  testWidgets('FR-ANN-04 silmeye cevap gelmezse istek yinelenmez, liste '
      'yeniden okunur', (tester) async {
    await open(tester);
    repository.writeError = _offline;
    await delete(tester, 2);
    expect(find.text(_noAnswer), findsOneWidget);
    expect(repository.deletedIds, [2]);
    expect(repository.listRequests, contains((page: 0, size: 20)));
    expect(ids(tester), [3, 2, 1]);
  });

  testWidgets('FR-MOB-14 kaydırınca sonraki sayfa gelir', (tester) async {
    repository.announcements = manyAnnouncements(25);
    await open(tester);
    for (var i = 0; i < 2; i++) {
      await tester.drag(
        find.byType(CustomScrollView).last,
        const Offset(0, -4000),
      );
      await tester.pumpAndSettle();
    }
    expect(repository.listRequests, [(page: 1, size: 20)]);
    expect(ids(tester), contains(1));
  });

  testWidgets('NFR-MOB-02 boşken metin, hatada "Tekrar dene" görünür', (
    tester,
  ) async {
    repository.announcements = [];
    await open(tester);
    expect(find.text('Henüz duyuru yok'), findsOneWidget);
    expect(find.text('Yeni duyuru'), findsOneWidget);

    repository.error = _offline;
    await open(tester);
    expect(find.byType(ErrorView), findsOneWidget);
    repository
      ..error = null
      ..announcements = manyAnnouncements(1);
    await tap(tester, find.text('Tekrar dene'));
    expect(ids(tester), [1]);
  });

  testWidgets('FR-ANN-02 alçak pencerede "Yeni duyuru" listeyle kayar', (
    tester,
  ) async {
    await open(tester, size: landscapePhone);
    await tap(tester, find.text('Yeni duyuru'));
    expect(find.byType(AnnouncementFormScreen), findsOneWidget);
  });
}
