// P11 – Kullanıcı detayı ekranı testleri
import 'dart:async';

import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/role_name.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:borsalig_mobile/screens/notifications/notifications_screen.dart';
import 'package:borsalig_mobile/screens/users/user_detail_screen.dart';
import 'package:borsalig_mobile/screens/users/user_row.dart';
import 'package:borsalig_mobile/screens/users/users_screen.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/info_row.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/fake_settings_storage.dart';
import '../../support/fake_user_repository.dart';
import '../../support/pump_session.dart';
import '../../support/test_users.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');
const _noAnswer = 'Sunucudan cevap gelmedi. İşlem yapılmış olabilir.';
const _lastAdmin = 'Sistemde en az bir aktif Admin kalmalı';
const _hasHistory =
    'Emri, lig üyeliği veya duyurusu olan kullanıcı silinemez, '
    'pasifleştirebilirsiniz';
const _ownAccount = 'Kendi hesabınızda bu işlemi yapamazsınız';
const _labels = ['Rolü değiştir', 'Pasifleştir', 'Kullanıcıyı sil'];

User _withCodes(Set<String> codes) => User(
  id: 40,
  email: 'deneme@example.com',
  displayName: 'Deneme',
  roleCode: 'DENEME',
  permissions: {Permissions.userRead, ...codes},
);

void main() {
  late FakeBackend backend;
  late FakeUserRepository repository;
  late FakeAuthRepository auth;
  late ProviderContainer container;

  setUp(() {
    backend = FakeBackend();
    auth = FakeAuthRepository(user: admin);
    repository = backend.users
      ..users = [
        adminUser(31, name: 'Onur Çelik', email: 'onur@example.com'),
        adminUser(29, name: 'Can Kaya', role: 'VIEWER', isActive: false),
        adminUser(1, name: 'Ada Admin', role: 'ADMIN'),
      ];
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder rowOf(String name) => find.widgetWithText(UserRow, name);
  Finder button(String label) => find.widgetWithText(OutlinedButton, label);

  bool isEnabled(WidgetTester tester, String label) =>
      tester.widget<OutlinedButton>(button(label)).enabled;

  /// Satırına basıp [name] adlı kullanıcının detayını açar.
  Future<void> open(
    WidgetTester tester, {
    String name = 'Onur Çelik',
    User user = admin,
    bool developerMode = false,
  }) async {
    auth.user = user;
    container = await pumpSession(
      tester,
      auth,
      savedToken: 'token-1',
      settings: FakeSettingsStorage(developerMode: developerMode),
      overrides: backend.overrides,
    );
    unawaited(container.read(routerProvider).push(Routes.users));
    await tester.pumpAndSettle();
    await tap(tester, rowOf(name));
    expect(find.byType(UserDetailScreen), findsOneWidget);
  }

  Future<void> back(WidgetTester tester) async {
    await tap(tester, find.byTooltip('Geri'));
    expect(find.byType(UsersScreen), findsOneWidget);
  }

  String valueOf(WidgetTester tester, String label) => tester
      .widgetList<InfoRow>(find.byType(InfoRow))
      .firstWhere((row) => row.label == label)
      .value;

  /// Butona ve onay diyaloğundaki aynı adlı butona basar.
  Future<void> confirm(WidgetTester tester, String label) async {
    await tap(tester, button(label));
    await tap(tester, find.widgetWithText(FilledButton, label));
  }

  /// Diyalogda [role] seçilir ve onaylanır.
  Future<void> changeRole(WidgetTester tester, RoleName role) async {
    await tap(tester, button('Rolü değiştir'));
    await tap(tester, find.widgetWithText(RadioListTile<RoleName>, role.label));
    await tap(tester, find.widgetWithText(FilledButton, 'Rolü değiştir'));
  }

  void removeElsewhere(int id) => repository.users = [
    for (final user in repository.users)
      if (user.id != id) user,
  ];

  testWidgets('FR-USR-02 ad ve e-posta bantta; durum, rol ve kayıt zamanı '
      'satırlardadır', (tester) async {
    await open(tester);
    final bar = tester.widget<AppTopBar>(find.byType(AppTopBar));
    expect((bar.title, bar.subtitle), ('Onur Çelik', 'onur@example.com'));
    expect(valueOf(tester, 'Durum'), 'Aktif');
    expect(valueOf(tester, 'Rol'), 'Yatırımcı');
    expect(valueOf(tester, 'Kayıt'), '15.12.2026 13:22');
    expect(
      tester.widget<StatusBadge>(find.byType(StatusBadge)).tone,
      BadgeTone.green,
    );
    expect(repository.detailIds, [31]);

    await back(tester);
    await tap(tester, rowOf('Can Kaya'));
    expect(valueOf(tester, 'Durum'), 'Pasif');
    expect(
      tester.widget<StatusBadge>(find.byType(StatusBadge)).tone,
      BadgeTone.gray,
    );
    expect(button('Aktifleştir'), findsOneWidget);
    expect(button('Pasifleştir'), findsNothing);
  });

  testWidgets('FR-USR-02 başka yerden silinen kullanıcı ilk okumada mesajla '
      'görünür, liste yenilenir', (tester) async {
    await open(tester);
    await back(tester);
    removeElsewhere(31);
    await tap(tester, rowOf('Onur Çelik'));
    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text('Kayıt bulunamadı'), findsOneWidget);
    expect(find.text('Kullanıcı bulunamadı'), findsOneWidget);
    for (final label in _labels) {
      expect(find.text(label), findsNothing);
    }

    final gate = repository.gate = Completer<void>();
    await tap(tester, find.text('Tekrar dene'));
    expect(find.byType(LoadingView), findsOneWidget);
    repository.gate = null;
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(ErrorView), findsOneWidget);

    await back(tester);
    expect(rowOf('Onur Çelik'), findsNothing);
  });

  testWidgets('FR-USR-04 diyalogda bugünkü rol seçilidir, başka rol seçilmeden '
      'onaylanamaz', (tester) async {
    await open(tester);
    await tap(tester, button('Rolü değiştir'));
    final dialog = find.byType(AlertDialog);
    for (final role in RoleName.values) {
      for (final text in [role.label, role.description]) {
        expect(
          find.descendant(of: dialog, matching: find.text(text)),
          findsOneWidget,
        );
      }
    }
    RoleName? selected() => tester
        .widget<RadioGroup<RoleName>>(find.byType(RadioGroup<RoleName>))
        .groupValue;
    bool canConfirm() => tester
        .widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Rolü değiştir'),
        )
        .enabled;
    Finder option(RoleName role) =>
        find.widgetWithText(RadioListTile<RoleName>, role.label);

    expect(selected(), RoleName.investor);
    expect(canConfirm(), isFalse);
    await tap(tester, option(RoleName.admin));
    expect(selected(), RoleName.admin);
    expect(canConfirm(), isTrue);
    await tap(tester, option(RoleName.investor));
    expect(canConfirm(), isFalse);

    await tap(tester, option(RoleName.viewer));
    await tap(tester, find.text('Vazgeç'));
    expect(dialog, findsNothing);
    expect(repository.roleChanges, isEmpty);
    expect(valueOf(tester, 'Rol'), 'Yatırımcı');
  });

  testWidgets('FR-USR-04 rol değişince detay ve satır hemen değişir', (
    tester,
  ) async {
    await open(tester);
    await changeRole(tester, RoleName.marketManager);
    expect(repository.roleChanges, [(31, RoleName.marketManager)]);
    expect(find.text('Rol değiştirildi'), findsOneWidget);
    expect(valueOf(tester, 'Rol'), 'Piyasa Yöneticisi');
    await back(tester);
    expect(find.text('Piyasa Yöneticisi'), findsOneWidget);
    expect(repository.listRequests, hasLength(1));
    expect(repository.detailIds, [31]);
  });

  testWidgets('FR-USR-04 rol süzgecine uymayan satır listeden kalkar', (
    tester,
  ) async {
    await open(tester);
    await back(tester);
    await tap(tester, find.text('Tüm roller'));
    await tap(tester, find.widgetWithText(MenuItemButton, 'Yatırımcı'));
    await tap(tester, rowOf('Onur Çelik'));
    await changeRole(tester, RoleName.viewer);
    await back(tester);
    expect(rowOf('Onur Çelik'), findsNothing);
    expect(find.text('Aramana uyan kullanıcı yok'), findsOneWidget);
  });

  testWidgets('FR-USR-04 istek sürerken üç buton da kilitlidir', (
    tester,
  ) async {
    await open(tester);
    final gate = repository.gate = Completer<void>();
    await changeRole(tester, RoleName.viewer);
    expect(find.text('Rol değiştiriliyor'), findsOneWidget);
    for (final label in [
      'Rol değiştiriliyor',
      'Pasifleştir',
      'Kullanıcıyı sil',
    ]) {
      expect(isEnabled(tester, label), isFalse, reason: label);
      await tester.tap(button(label), warnIfMissed: false);
    }
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    repository.gate = null;
    gate.complete();
    await tester.pumpAndSettle();
    expect(repository.roleChanges, hasLength(1));
    for (final label in _labels) {
      expect(isEnabled(tester, label), isTrue, reason: label);
    }
  });

  testWidgets('NFR-API-03 bilinmeyen rolde diyalogda seçili rol yoktur', (
    tester,
  ) async {
    repository.users = [adminUser(7, name: 'Eski Hesap', role: 'AUDITOR')];
    await open(tester, name: 'Eski Hesap');
    expect(valueOf(tester, 'Rol'), 'AUDITOR');
    await tap(tester, button('Rolü değiştir'));
    expect(
      tester
          .widget<RadioGroup<RoleName>>(find.byType(RadioGroup<RoleName>))
          .groupValue,
      isNull,
    );
    await tap(tester, find.text('Yatırımcı'));
    await tap(tester, find.widgetWithText(FilledButton, 'Rolü değiştir'));
    expect(repository.roleChanges, [(7, RoleName.investor)]);
    expect(valueOf(tester, 'Rol'), 'Yatırımcı');
  });

  testWidgets('FR-USR-05 pasifleştirme onay ister, aktifleştirme '
      'istemez', (tester) async {
    await open(tester);
    await tap(tester, button('Pasifleştir'));
    expect(find.text('Onur Çelik pasifleştirilsin mi?'), findsOneWidget);
    expect(
      find.text(
        'Kullanıcı oturumdan çıkarılır, giriş yapamaz. '
        'Sonra yeniden aktifleştirebilirsin.',
      ),
      findsOneWidget,
    );
    await tap(tester, find.text('Vazgeç'));
    expect(repository.activeChanges, isEmpty);

    await confirm(tester, 'Pasifleştir');
    expect(find.text('Kullanıcı pasifleştirildi'), findsOneWidget);
    expect(valueOf(tester, 'Durum'), 'Pasif');

    await tap(tester, button('Aktifleştir'));
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Kullanıcı aktifleştirildi'), findsOneWidget);
    expect(valueOf(tester, 'Durum'), 'Aktif');
    expect(repository.activeChanges, [(31, false), (31, true)]);

    await confirm(tester, 'Pasifleştir');
    await back(tester);
    expect(
      find.descendant(of: rowOf('Onur Çelik'), matching: find.text('Pasif')),
      findsOneWidget,
    );
    expect(repository.listRequests, hasLength(1));
  });

  testWidgets('FR-USR-06 kendi hesabında üç buton yoktur, geliştirici modunda '
      'da', (tester) async {
    for (final developerMode in [false, true]) {
      await open(tester, name: 'Ada Admin', developerMode: developerMode);
      for (final label in _labels) {
        expect(find.text(label), findsNothing, reason: label);
      }
      expect(find.byType(OutlinedButton), findsNothing);
      expect(find.text('geliştirici'), findsNothing);
      expect(
        find.widgetWithText(
          InfoBox,
          "Bu senin hesabın. Adını ve şifreni Profil'den değiştirirsin.",
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('FR-USR-06 backend\'in 422 mesajı aynen görünür, hiçbir şey '
      'değişmez', (tester) async {
    await open(tester);
    for (final (message, action) in [
      (_lastAdmin, () => confirm(tester, 'Pasifleştir')),
      (_ownAccount, () => changeRole(tester, RoleName.viewer)),
    ]) {
      repository.writeError = ApiException(
        status: 422,
        code: '1004',
        message: message,
      );
      await action();
      expect(find.widgetWithText(SnackBar, message), findsOneWidget);
      expect(valueOf(tester, 'Durum'), 'Aktif');
      expect(valueOf(tester, 'Rol'), 'Yatırımcı');
    }
    expect(repository.detailIds, [31]);
    expect(repository.listRequests, hasLength(1));
  });

  testWidgets('FR-USR-07 silme onay ister, sonra listeye dönülür ve satır '
      'kalkar', (tester) async {
    await open(tester);
    await tap(tester, button('Kullanıcıyı sil'));
    expect(find.text('Kullanıcı silinsin mi?'), findsOneWidget);
    expect(
      find.text('Onur Çelik silinir. Bu işlem geri alınamaz.'),
      findsOneWidget,
    );
    await tap(tester, find.text('Vazgeç'));
    expect(repository.deletedIds, isEmpty);

    await confirm(tester, 'Kullanıcıyı sil');
    expect(find.byType(UsersScreen), findsOneWidget);
    expect(find.text('Kullanıcı silindi'), findsOneWidget);
    expect(rowOf('Onur Çelik'), findsNothing);
    expect(repository.deletedIds, [31]);
    expect(repository.listRequests, hasLength(1));
    expect(repository.detailIds, [31]);
  });

  testWidgets('FR-USR-07 geçmişi olan silinemez: mesaj aynen, satır kalır, '
      'başka öneri yoktur', (tester) async {
    await open(tester);
    repository.writeError = const ApiException(
      status: 422,
      code: '1004',
      message: _hasHistory,
    );
    await confirm(tester, 'Kullanıcıyı sil');
    final bar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(find.widgetWithText(SnackBar, _hasHistory), findsOneWidget);
    expect(bar.action, isNull);
    expect(find.byType(AlertDialog), findsNothing);
    expect(button('Pasifleştir'), findsOneWidget, reason: 'sadece sayfadaki');
    await back(tester);
    expect(rowOf('Onur Çelik'), findsOneWidget);
  });

  testWidgets('FR-USR-07 silme cevabı gelmezse yinelenmez, veri yeniden '
      'okunur', (tester) async {
    await open(tester);
    repository.writeError = _offline;
    await confirm(tester, 'Kullanıcıyı sil');
    expect(find.text(_noAnswer), findsOneWidget);
    expect(find.byType(UserDetailScreen), findsOneWidget);
    expect(valueOf(tester, 'Durum'), 'Aktif');
    expect(repository.deletedIds, [31]);
    expect(repository.listRequests, hasLength(2));
    expect(repository.detailIds, [31, 31]);

    // Silme aslında yapılmışsa eski bilgiler ekranda kalmaz.
    removeElsewhere(31);
    await confirm(tester, 'Kullanıcıyı sil');
    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text('Onur Çelik'), findsNothing);
  });

  testWidgets('NFR-MOB-02 yeniden okuma da hata alırsa son bilgiler şeritle '
      'kalır', (tester) async {
    await open(tester);
    repository
      ..writeError = _offline
      ..error = _offline;
    await confirm(tester, 'Pasifleştir');
    expect(find.text('Kullanıcı güncellenemiyor'), findsOneWidget);
    expect(valueOf(tester, 'Durum'), 'Aktif');

    repository
      ..writeError = null
      ..error = null;
    await confirm(tester, 'Pasifleştir');
    expect(find.text('Kullanıcı güncellenemiyor'), findsNothing);
    expect(valueOf(tester, 'Durum'), 'Pasif');
  });

  testWidgets('FR-USR-07 silme sürerken açılan sayfa kapanmaz, dönünce '
      '"Kayıt bulunamadı" görünür', (tester) async {
    await open(tester);
    final gate = repository.gate = Completer<void>();
    await confirm(tester, 'Kullanıcıyı sil');
    await tap(tester, find.byTooltip('Bildirimler'));
    repository.gate = null;
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsScreen), findsOneWidget);
    expect(find.text('Kullanıcı silindi'), findsOneWidget);

    await tap(tester, find.byTooltip('Geri'));
    expect(find.text('Kayıt bulunamadı'), findsOneWidget);
    await back(tester);
    expect(rowOf('Onur Çelik'), findsNothing);
  });

  testWidgets('FR-USR-07 silme sürerken detay kapansa da sonuç söylenir, satır '
      'kalkar', (tester) async {
    await open(tester);
    final gate = repository.gate = Completer<void>();
    await confirm(tester, 'Kullanıcıyı sil');
    expect(find.text('Kullanıcı siliniyor'), findsOneWidget);
    await back(tester);
    expect(rowOf('Onur Çelik'), findsOneWidget, reason: 'cevap bekleniyor');
    repository.gate = null;
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(UsersScreen), findsOneWidget);
    expect(find.text('Kullanıcı silindi'), findsOneWidget);
    expect(rowOf('Onur Çelik'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('FR-USR-04 başka yerden silinen kullanıcıda işlem mesaj verir, '
      'liste yenilenir', (tester) async {
    await open(tester);
    removeElsewhere(31);
    await changeRole(tester, RoleName.viewer);
    expect(
      find.widgetWithText(SnackBar, 'Kullanıcı bulunamadı'),
      findsOneWidget,
    );
    await back(tester);
    expect(rowOf('Onur Çelik'), findsNothing);
    expect(repository.listRequests, hasLength(2));
  });

  testWidgets('FR-USR-08 her buton kendi yetki kodunu ister', (tester) async {
    for (final (codes, visible) in [
      (const <String>{}, const <String>[]),
      (const {Permissions.userUpdate}, ['Rolü değiştir', 'Pasifleştir']),
      (const {Permissions.userDelete}, ['Kullanıcıyı sil']),
    ]) {
      await open(tester, user: _withCodes(codes));
      expect(
        [
          for (final label in _labels)
            if (button(label).evaluate().isNotEmpty) label,
        ],
        visible,
        reason: '$codes',
      );
    }
  });

  testWidgets('FR-MOB-13 geliştirici modunda izinsiz butonlar işaretlidir, '
      '403\'ün mesajı ikinci kez gösterilmez', (tester) async {
    await open(tester, user: _withCodes(const {}), developerMode: true);
    expect(find.text('geliştirici'), findsNWidgets(3));
    repository.writeError = const ApiException(
      status: 403,
      message: 'Bu işlem için yetkiniz yok',
      handledBySession: true,
    );
    await confirm(tester, 'Kullanıcıyı sil');
    expect(repository.deletedIds, [31], reason: 'kararı backend verir');
    expect(find.byType(SnackBar), findsNothing);
    expect(find.byType(UserDetailScreen), findsOneWidget);
  });

  testWidgets('FR-MOB-06 sayfa açıkken USER_READ kalkarsa Ana sayfa '
      'açılır', (tester) async {
    await open(tester);
    auth.user = viewer;
    await refreshPermissions(tester, container);
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text('Bu sayfaya erişim yetkin yok'), findsOneWidget);
  });
}
