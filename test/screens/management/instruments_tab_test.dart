// P13 – Piyasa yönetimi: Varlıklar sekmesi testleri
import 'dart:async';

import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/instrument_row.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/refresh_bar.dart';
import 'package:borsalig_mobile/widgets/row_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/fake_instrument_repository.dart';
import '../../support/pump_app.dart';
import '../../support/pump_session.dart';
import '../../support/test_market_data.dart';
import '../../support/test_users.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');
const _noAnswer = 'Sunucudan cevap gelmedi. İşlem yapılmış olabilir.';
const _inUseTitle = 'Varlık silinemedi';

User _managerWithout(String code) => User(
  id: marketManager.id,
  email: marketManager.email,
  displayName: marketManager.displayName,
  roleCode: marketManager.roleCode,
  permissions: {...marketManager.permissions}..remove(code),
);

void main() {
  late FakeBackend backend;
  late FakeInstrumentRepository repository;

  setUp(() {
    backend = FakeBackend();
    repository = backend.instruments
      ..instruments = [
        ...instruments,
        instrument(
          40,
          'ESKI',
          name: 'Eski varlık',
          sectorId: 7,
          sectorName: 'Teknoloji',
          price: 12.5,
          active: false,
        ),
      ];
  });

  Future<ProviderContainer> open(
    WidgetTester tester, {
    User user = marketManager,
    Size size = normalPhone,
    bool settle = true,
  }) async {
    final container = await pumpSession(
      tester,
      FakeAuthRepository(user: user),
      savedToken: 'token-1',
      size: size,
      overrides: backend.overrides,
    );
    unawaited(container.read(routerProvider).push(Routes.marketManagement));
    settle ? await tester.pumpAndSettle() : await tester.pump();
    await tester.pump();
    repository.listRequests.removeRange(0, repository.listRequests.length - 1);
    return container;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  List<String> symbols(WidgetTester tester) => [
    for (final row in tester.widgetList<InstrumentRow>(
      find.byType(InstrumentRow),
    ))
      row.symbol,
  ];

  Finder inDialog(String text) =>
      find.descendant(of: find.byType(AlertDialog), matching: find.text(text));
  Finder menu(String symbol) => find.byTooltip('$symbol seçenekleri');

  /// "Sil"i seçer, onay diyaloğu açık kalır.
  Future<void> chooseDelete(WidgetTester tester, String symbol) async {
    await tap(tester, menu(symbol));
    await tap(tester, find.text('Sil'));
  }

  Future<void> delete(WidgetTester tester, String symbol) async {
    await chooseDelete(tester, symbol);
    await tap(tester, inDialog('Varlığı sil'));
  }

  testWidgets('FR-MKT-11 listede pasif varlık da vardır, rozetiyle '
      'görünür', (tester) async {
    await open(tester);
    expect(repository.listRequests.single.filter.includeInactive, isTrue);
    final rows = {
      for (final row in tester.widgetList<InstrumentRow>(
        find.byType(InstrumentRow),
      ))
        row.symbol: row,
    };
    expect(rows['ESKI']!.isPassive, isTrue);
    expect(rows['AKBNK']!.isPassive, isFalse);
    expect(find.text('Pasif'), findsOneWidget);
    final row = rows['AKBNK']!;
    expect((row.name, row.price, row.note), ('Akbank', 58.2, 'BIST'));
  });

  testWidgets('FR-MKT-11 süzgeç pasifleri korur, boşta "Filtreleri '
      'temizle" hepsini getirir', (tester) async {
    await open(tester);
    await tap(tester, find.widgetWithText(InkWell, 'BIST').first);
    expect(symbols(tester), ['AKBNK', 'PGSUS', 'THYAO', 'ESKI']);

    await tap(tester, find.widgetWithText(InkWell, 'FX').first);
    await tap(tester, find.text('Tüm sektörler'));
    await tap(tester, find.text('Bankacılık').last);
    expect(find.text('Bu süzgece uyan varlık yok'), findsOneWidget);
    await tap(tester, find.text('Filtreleri temizle'));
    expect(symbols(tester), contains('ESKI'));
    expect(repository.listRequests.last.filter.includeInactive, isTrue);
  });

  testWidgets('FR-MOB-14 kaydırınca sonraki sayfa gelir', (tester) async {
    repository.instruments = manyInstruments(25);
    await open(tester);
    for (var i = 0; i < 2; i++) {
      await tester.drag(
        find.byType(CustomScrollView).last,
        const Offset(0, -2500),
      );
      await tester.pumpAndSettle();
    }
    expect([for (final r in repository.listRequests) r.page], [0, 1]);
    expect(find.text('V024'), findsOneWidget);
  });

  testWidgets('FR-MKT-12 silme onay ister, vazgeçince istek gitmez', (
    tester,
  ) async {
    await open(tester);
    await chooseDelete(tester, 'AKBNK');
    expect(inDialog('AKBNK silinsin mi?'), findsOneWidget);
    expect(inDialog('Varlık silinir. Bu işlem geri alınamaz.'), findsOneWidget);
    await tap(tester, inDialog('Vazgeç'));
    expect(repository.deletedIds, isEmpty);
    expect(symbols(tester), contains('AKBNK'));
  });

  testWidgets('FR-MKT-12 silinen varlığın satırı hemen kalkar', (tester) async {
    await open(tester);
    await delete(tester, 'AKBNK');
    expect(repository.deletedIds, [2]);
    expect(find.text('Varlık silindi'), findsOneWidget);
    expect(symbols(tester), isNot(contains('AKBNK')));
    expect(repository.listRequests, hasLength(1), reason: 'liste okunmadı');
  });

  testWidgets('FR-MKT-12 silme sürerken satırın menüsü kapalıdır, tek istek '
      'gider', (tester) async {
    await open(tester);
    repository.writeGate = Completer();
    await delete(tester, 'AKBNK');
    RowMenu rowMenu(String symbol) => tester.widget(
      find.ancestor(of: menu(symbol), matching: find.byType(RowMenu)),
    );
    expect(rowMenu('AKBNK').enabled, isFalse);
    expect(rowMenu('THYAO').enabled, isTrue);
    await tester.tap(menu('AKBNK'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Sil'), findsNothing);
    repository.writeGate!.complete();
    await tester.pumpAndSettle();
    expect(repository.deletedIds, [2]);
  });

  testWidgets('FR-MKT-12 silmeden önce istenmiş yenileme satırı geri '
      'getirmez', (tester) async {
    await open(tester);
    final late = repository.gate = Completer();
    await tester.pump(const Duration(seconds: 5));
    expect(repository.listRequests, hasLength(2), reason: 'yenileme sürüyor');
    repository.gate = null;
    await delete(tester, 'AKBNK');
    late.complete();
    await tester.pumpAndSettle();
    expect(symbols(tester), isNot(contains('AKBNK')));
    expect(symbols(tester), contains('THYAO'));
  });

  testWidgets('FR-MKT-12 kullanılan varlıkta mesaj aynen görünür, '
      '"Pasifleştir" seçilince liste hemen okunur', (tester) async {
    await open(tester);
    repository.writeError = instrumentInUse;
    await delete(tester, 'AKBNK');
    expect(inDialog(_inUseTitle), findsOneWidget);
    expect(inDialog(instrumentInUse.message), findsOneWidget);
    expect(inDialog('Vazgeç'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    repository.writeError = null;
    await tap(tester, inDialog('Pasifleştir'));
    final (id, request) = repository.updates.single;
    expect(id, 2);
    expect(request.toJson(), {
      'name': 'Akbank',
      'sectorId': 2,
      'active': false,
    });
    expect(find.byType(AlertDialog), findsNothing, reason: 'yeniden sorulmaz');
    expect(find.text('Varlık pasifleştirildi'), findsOneWidget);
    expect(repository.listRequests, hasLength(2));
    final row = tester.widget<InstrumentRow>(
      find.ancestor(of: menu('AKBNK'), matching: find.byType(InstrumentRow)),
    );
    expect(row.isPassive, isTrue);
  });

  testWidgets('FR-MKT-12 "Vazgeç" varlığa dokunmaz', (tester) async {
    await open(tester);
    repository.writeError = instrumentInUse;
    await delete(tester, 'AKBNK');
    await tap(tester, inDialog('Vazgeç'));
    expect(repository.updates, isEmpty);
    expect(symbols(tester), contains('AKBNK'));
  });

  testWidgets('FR-MKT-12 pasifleştirirken süren yenilemenin eski cevabı '
      'ekranda kalmaz', (tester) async {
    await open(tester);
    repository.writeError = instrumentInUse;
    await delete(tester, 'AKBNK');
    repository.writeError = null;
    final late = repository.gate = Completer();
    await tester.pump(const Duration(seconds: 5));
    repository.gate = null;
    await tap(tester, inDialog('Pasifleştir'));
    late.complete();
    await tester.pumpAndSettle();
    final row = tester.widget<InstrumentRow>(
      find.ancestor(of: menu('AKBNK'), matching: find.byType(InstrumentRow)),
    );
    expect(row.isPassive, isTrue);
  });

  testWidgets('FR-MKT-12 pasifleştirmeye cevap gelmezse mesaj görünür, istek '
      'yinelenmez, liste okunur', (tester) async {
    await open(tester);
    repository.writeError = instrumentInUse;
    await delete(tester, 'AKBNK');
    repository.writeError = _offline;
    await tap(tester, inDialog('Pasifleştir'));
    expect(find.text(_noAnswer), findsOneWidget);
    expect(repository.updates, hasLength(1));
    expect(repository.listRequests, hasLength(2));
  });

  testWidgets('FR-MKT-12 varlık zaten pasifse veya INSTRUMENT_UPDATE yoksa '
      'öneri yoktur', (tester) async {
    for (final (user, symbol) in [
      (marketManager, 'ESKI'),
      (_managerWithout(Permissions.instrumentUpdate), 'AKBNK'),
    ]) {
      repository.writeError = instrumentInUse;
      await open(tester, user: user);
      await delete(tester, symbol);
      expect(inDialog(instrumentInUse.message), findsOneWidget);
      expect(inDialog('Pasifleştir'), findsNothing);
      await tap(tester, inDialog('Kapat'));
      expect(repository.updates, isEmpty);
    }
  });

  testWidgets('FR-MKT-12 başkasının sildiği varlıkta mesaj görünür, satır '
      'kalkar', (tester) async {
    await open(tester);
    repository.writeError = const ApiException(
      status: 404,
      message: 'Varlık bulunamadı',
    );
    await delete(tester, 'AKBNK');
    expect(find.text('Varlık bulunamadı'), findsOneWidget);
    expect(symbols(tester), isNot(contains('AKBNK')));
  });

  testWidgets('FR-MKT-12 silmeye cevap gelmezse satır kalır, istek '
      'yinelenmez', (tester) async {
    await open(tester);
    repository.writeError = _offline;
    await delete(tester, 'AKBNK');
    expect(find.text(_noAnswer), findsOneWidget);
    expect(symbols(tester), contains('AKBNK'));
    expect(repository.deletedIds, [2]);
  });

  testWidgets('FR-MKT-13 sadece ekleme kodu olan pasifleri görmez', (
    tester,
  ) async {
    // Backend parametreyi yok sayar, pasif varlık cevapta gelmez.
    repository.instruments = instruments;
    await open(
      tester,
      user: User(
        id: 14,
        email: marketManager.email,
        displayName: marketManager.displayName,
        roleCode: 'DENEME',
        permissions: const {Permissions.instrumentCreate},
      ),
    );
    expect(find.text('Pasif'), findsNothing);
    expect(find.byType(RowMenu), findsNothing);
    expect(find.text('Varlık ekle'), findsOneWidget);
  });

  testWidgets('NFR-MOB-02 okunurken iskelet, hatada "Tekrar dene"', (
    tester,
  ) async {
    repository.error = _offline;
    backend.markets.error = _offline;
    await open(tester);
    expect(find.byType(ErrorView), findsOneWidget);
    repository.error = null;
    backend.markets.error = null;
    await tap(
      tester,
      find.descendant(
        of: find.byType(ErrorView),
        matching: find.text('Tekrar dene'),
      ),
    );
    expect(symbols(tester), contains('AKBNK'));
    expect(find.text('Tüm sektörler'), findsOneWidget);
    expect(find.byType(LoadingView), findsNothing);
  });

  testWidgets('NFR-MOB-02 yenileme hatasında son veri kalır, şerit '
      'çıkar', (tester) async {
    await open(tester);
    repository.error = _offline;
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(symbols(tester), contains('AKBNK'));
    expect(find.byType(StaleBar), findsOneWidget);
  });

  testWidgets('NFR-MOB-01 alçak pencerede "Varlık ekle" listeyle '
      'kayar', (tester) async {
    await open(tester, size: landscapePhone);
    expect(find.text('Varlık ekle'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
