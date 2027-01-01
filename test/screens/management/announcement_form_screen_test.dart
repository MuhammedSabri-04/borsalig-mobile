// P13 – Duyuru yaz ve düzenle ekranı testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/screens/management/announcement_form_screen.dart';
import 'package:borsalig_mobile/screens/management/market_management_screen.dart';
import 'package:borsalig_mobile/widgets/action_bar.dart';
import 'package:borsalig_mobile/widgets/announcement_row.dart';
import 'package:borsalig_mobile/widgets/app_text_field.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/notification_bell.dart';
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

void main() {
  late FakeBackend backend;
  late FakeAnnouncementRepository repository;
  late ProviderContainer container;

  setUp(() {
    backend = FakeBackend();
    repository = backend.announcements..announcements = manyAnnouncements(2);
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> start(
    WidgetTester tester, {
    User? user,
    Size size = normalPhone,
  }) async {
    container = await pumpSession(
      tester,
      FakeAuthRepository(user: user ?? marketManager),
      savedToken: 'token-1',
      size: size,
      overrides: backend.overrides,
    );
  }

  /// Ana sayfadaki bağlantıdan yeni duyuru.
  Future<void> openNew(WidgetTester tester, {Size size = normalPhone}) async {
    await start(tester, size: size);
    await tap(tester, find.text('Yeni duyuru'));
    expect(find.byType(AnnouncementFormScreen), findsOneWidget);
  }

  /// Duyurular sekmesindeki [id] numaralı satırdan düzenleme.
  Future<void> openEdit(WidgetTester tester, int id) async {
    await start(tester);
    unawaited(container.read(routerProvider).push(Routes.marketManagement));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Duyurular'));
    await tap(
      tester,
      find.descendant(
        of: find.byKey(ValueKey(id)),
        matching: find.text('Düzenle'),
      ),
    );
    expect(find.byType(AnnouncementFormScreen), findsOneWidget);
  }

  /// [finder] formun kayan alanında, üst bantla alttaki buton arasında mı?
  bool isInView(WidgetTester tester, Finder finder) {
    final view = tester.getRect(
      find.descendant(
        of: find.byType(ActionBarBody),
        matching: find.byType(SingleChildScrollView),
      ),
    );
    final rect = tester.getRect(finder);
    return rect.top >= view.top && rect.bottom <= view.bottom;
  }

  Finder field(String label) => find.descendant(
    of: find.byWidgetPredicate(
      (widget) => widget is AppTextField && widget.label == label,
    ),
    matching: find.byType(TextFormField),
  );
  Finder inBox(String text) =>
      find.descendant(of: find.byType(InfoBox), matching: find.text(text));
  final publish = find.widgetWithText(FilledButton, 'Duyuruyu yayınla');
  final save = find.widgetWithText(FilledButton, 'Kaydet');

  String textOf(WidgetTester tester, String label) =>
      tester.widget<TextFormField>(field(label)).controller!.text;

  List<String> titles(WidgetTester tester) => [
    for (final row in tester.widgetList<AnnouncementRow>(
      find.byType(AnnouncementRow),
    ))
      row.announcement.title,
  ];

  testWidgets('FR-ANN-02 boş formda kurallar görünür, istek gitmez', (
    tester,
  ) async {
    await openNew(tester);
    expect(find.byType(NotificationBell), findsNothing);
    await tester.enterText(field('Başlık'), ' ab ');
    await tester.enterText(field('Metin'), ' \n ');
    await tap(tester, publish);
    expect(find.text('Başlık 3-100 karakter olmalı'), findsOneWidget);
    expect(find.text('Metin boş olamaz'), findsOneWidget);
    expect(repository.created, isEmpty);
  });

  testWidgets('FR-ANN-02 duyuru satır sonları ve emojisiyle gider, Ana '
      'sayfada en üsttedir', (tester) async {
    await openNew(tester);
    await tester.enterText(field('Başlık'), '  Bakım ');
    await tester.enterText(field('Metin'), ' İlk satır\n\nSon satır 🚀\n');
    await tap(tester, publish);
    expect(repository.created.single.toJson(), {
      'title': 'Bakım',
      'body': 'İlk satır\n\nSon satır 🚀',
    });
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text('Duyuru yayınlandı'), findsOneWidget);
    expect(titles(tester), ['Bakım', 'Duyuru 2', 'Duyuru 1']);
  });

  testWidgets('FR-ANN-02 sayaç kırpılmış metni backend gibi sayar, '
      '2.001 karakter gönderilmez', (tester) async {
    await openNew(tester);
    expect(find.text('2.000 karakter kaldı'), findsOneWidget);
    // Emoji iki sayılır, baştaki ve sondaki boşluk sayılmaz.
    await tester.enterText(field('Metin'), '  ${'a' * 86}🚀 \n');
    await tester.pump();
    expect(find.text('1.912 karakter kaldı'), findsOneWidget);

    await tester.enterText(field('Başlık'), 'Uzun');
    await tester.enterText(field('Metin'), 'a' * 2012);
    await tester.pump();
    expect(find.text('12 karakter fazla'), findsOneWidget);
    await tap(tester, publish);
    expect(find.text('Metin en fazla 2000 karakter olabilir'), findsOneWidget);
    expect(repository.created, isEmpty);

    await tester.enterText(field('Metin'), '${'a' * 1998}🚀');
    await tester.pump();
    expect(find.text('0 karakter kaldı'), findsOneWidget);
    await tap(tester, publish);
    expect(repository.created, hasLength(1));
  });

  testWidgets('FR-ANN-02 cevap gelmezse mesaj kutudadır, istek yinelenmez, '
      'form dolu kalır', (tester) async {
    await openNew(tester);
    repository.writeError = _offline;
    await tester.enterText(field('Başlık'), 'Bakım');
    await tester.enterText(field('Metin'), 'Metin');
    await tap(tester, publish);
    await tester.pump(const Duration(minutes: 1));
    expect(inBox(_noAnswer), findsOneWidget);
    expect(repository.created, hasLength(1));
    expect(textOf(tester, 'Başlık'), 'Bakım');
  });

  testWidgets('FR-ANN-02 istek sürerken buton kilitlidir', (tester) async {
    await openNew(tester);
    repository.writeGate = Completer();
    await tester.enterText(field('Başlık'), 'Bakım');
    await tester.enterText(field('Metin'), 'Metin');
    await tap(tester, publish);
    await tester.tap(find.text('Duyuru yayınlanıyor'), warnIfMissed: false);
    await tester.pump();
    repository.writeGate!.complete();
    await tester.pumpAndSettle();
    expect(repository.created, hasLength(1));
  });

  testWidgets('FR-ANN-02 backend\'in alan hatası başlığın altındadır', (
    tester,
  ) async {
    await openNew(tester);
    repository.writeError = const ApiException(
      status: 400,
      message: 'Başlık hatalı',
      fieldErrors: {'title': 'Başlık hatalı'},
    );
    await tester.enterText(field('Başlık'), 'Bakım');
    await tester.enterText(field('Metin'), 'Metin');
    await tap(tester, publish);
    expect(find.text('Başlık hatalı'), findsOneWidget);
    expect(find.byType(InfoBox), findsNothing);
  });

  testWidgets('NFR-MOB-01 alçak ekranda uzun metnin altından gönderince '
      'ekran hatalı başlığa kayar', (tester) async {
    // Bölünmüş ekran gibi: buton altta sabit, form arkasında kayar.
    await openNew(tester, size: const Size(360, 540));
    await tester.enterText(field('Metin'), 'Uzun metin.\n' * 30);

    /// Form en alttayken gönderilir, "Başlık" yukarıda görünmez.
    Future<void> submitFromBottom(String error) async {
      // Yazılan alana kendiliğinden kayma bitsin, sonra alta inilsin.
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.textContaining('karakter kaldı'));
      await tester.pumpAndSettle();
      expect(isInView(tester, field('Başlık')), isFalse, reason: error);
      await tester.tap(publish);
      await tester.pumpAndSettle();
      expect(isInView(tester, find.text(error)), isTrue, reason: error);
    }

    await submitFromBottom('Başlık 3-100 karakter olmalı');

    await tester.enterText(field('Başlık'), 'Bakım');
    repository.writeError = const ApiException(
      status: 400,
      message: 'Başlık hatalı',
      fieldErrors: {'title': 'Başlık hatalı'},
    );
    await submitFromBottom('Başlık hatalı');
  });

  testWidgets('FR-ANN-03 düzenlemede form doludur, liste ve Ana sayfa '
      'yeniden okunur', (tester) async {
    await openEdit(tester, 1);
    expect(textOf(tester, 'Başlık'), 'Duyuru 1');
    expect(textOf(tester, 'Metin'), announcement(1).body);
    await tester.enterText(field('Başlık'), 'Yeni başlık');
    await tap(tester, save);
    final (id, request) = repository.updates.single;
    expect(
      (id, request.title, request.body),
      (1, 'Yeni başlık', announcement(1).body),
    );
    expect(find.text('Duyuru güncellendi'), findsOneWidget);
    expect(find.byType(MarketManagementScreen), findsOneWidget);
    expect(titles(tester), ['Duyuru 2', 'Yeni başlık']);
    expect(find.textContaining(', düzenlendi'), findsOneWidget);

    container.read(routerProvider).pop();
    await tester.pumpAndSettle();
    expect(titles(tester), ['Duyuru 2', 'Yeni başlık']);
  });

  testWidgets('FR-ANN-03 başkasının sildiği duyuruda mesaj kutudadır, liste '
      'yenilenir', (tester) async {
    await openEdit(tester, 1);
    repository.announcements = [announcement(2, title: 'Duyuru 2')];
    await tap(tester, save);
    expect(inBox(announcementNotFound.message), findsOneWidget);
    container.read(routerProvider).pop();
    await tester.pumpAndSettle();
    expect(titles(tester), ['Duyuru 2']);
  });

  testWidgets('FR-ANN-03 düzenleme sayfası kayıtsız açılırsa Piyasa '
      'yönetimi açılır', (tester) async {
    await start(tester);
    unawaited(container.read(routerProvider).push(Routes.editAnnouncement));
    await tester.pumpAndSettle();
    expect(find.byType(AnnouncementFormScreen), findsNothing);
    expect(find.byType(MarketManagementScreen), findsOneWidget);
  });

  testWidgets('FR-ANN-05 Ana sayfadaki "Yeni duyuru" ANNOUNCEMENT_CREATE '
      'ister', (tester) async {
    for (final (user, matcher) in [
      (marketManager, findsOneWidget),
      (admin, findsOneWidget),
      (investor, findsNothing),
      (viewer, findsNothing),
    ]) {
      await start(tester, user: user);
      expect(find.text('Yeni duyuru'), matcher, reason: user.roleCode);
    }
  });
}
