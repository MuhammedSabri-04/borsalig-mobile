// P13 – Varlık ekle ve düzenle ekranı testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/screens/management/instrument_form_screen.dart';
import 'package:borsalig_mobile/screens/management/market_management_screen.dart';
import 'package:borsalig_mobile/widgets/action_bar.dart';
import 'package:borsalig_mobile/widgets/app_text_field.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:borsalig_mobile/widgets/instrument_row.dart';
import 'package:borsalig_mobile/widgets/instrument_summary.dart';
import 'package:borsalig_mobile/widgets/notification_bell.dart';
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

/// Bölünmüş ekran gibi: buton altta sabit, form arkasında kayar.
const _lowScreen = Size(360, 540);
const _noAnswer = 'Sunucudan cevap gelmedi. İşlem yapılmış olabilir.';

void main() {
  late FakeBackend backend;
  late FakeInstrumentRepository repository;
  late ProviderContainer container;

  setUp(() {
    backend = FakeBackend();
    repository = backend.instruments
      ..instruments = [
        ...instruments,
        instrument(40, 'ESKI', name: 'Eski varlık', active: false),
      ];
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openList(WidgetTester tester, {Size size = normalPhone}) async {
    container = await pumpSession(
      tester,
      FakeAuthRepository(user: marketManager),
      savedToken: 'token-1',
      size: size,
      overrides: backend.overrides,
    );
    unawaited(container.read(routerProvider).push(Routes.marketManagement));
    await tester.pumpAndSettle();
  }

  /// Form açılır, üstünde 2 saniye geçer: liste artık görünmüyor sayılır.
  Future<void> openNew(WidgetTester tester, {Size size = normalPhone}) async {
    await openList(tester, size: size);
    await tap(tester, find.text('Varlık ekle'));
    expect(find.byType(InstrumentFormScreen), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  }

  Future<void> openEdit(WidgetTester tester, String symbol) async {
    await openList(tester);
    await tap(tester, find.byTooltip('$symbol seçenekleri'));
    await tap(tester, find.text('Düzenle'));
    expect(find.byType(InstrumentFormScreen), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  }

  Finder field(String label) => find.descendant(
    of: find.byWidgetPredicate(
      (widget) => widget is AppTextField && widget.label == label,
    ),
    matching: find.byType(TextFormField),
  );
  Finder inField(String label, String text) => find.descendant(
    of: find.ancestor(of: field(label), matching: find.byType(AppTextField)),
    matching: find.text(text),
  );
  Finder inBox(String text) =>
      find.descendant(of: find.byType(InfoBox), matching: find.text(text));
  Finder inDialog(String text) =>
      find.descendant(of: find.byType(AlertDialog), matching: find.text(text));
  Finder button(String label) => find.widgetWithText(FilledButton, label);
  final add = button('Varlığı ekle');
  final save = button('Kaydet');

  String textOf(WidgetTester tester, String label) =>
      tester.widget<TextFormField>(field(label)).controller!.text;

  /// Açılır listeden seçer.
  Future<void> choose(WidgetTester tester, String menu, String option) async {
    await tap(tester, find.text(menu));
    await tap(tester, find.text(option).last);
  }

  Future<void> fill(WidgetTester tester) async {
    await choose(tester, 'Piyasa', 'Kripto para piyasası');
    await choose(tester, 'Sektör', 'Teknoloji');
    await tester.enterText(field('Sembol'), 'deneme-1');
    await tester.enterText(field('Ad'), '  Deneme varlığı ');
    await tester.enterText(field('Başlangıç fiyatı (₺)'), '12,5');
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

  InstrumentRow row(WidgetTester tester, String symbol) => tester.widget(
    find.ancestor(
      of: find.byTooltip('$symbol seçenekleri'),
      matching: find.byType(InstrumentRow),
    ),
  );

  testWidgets('FR-MKT-10 boş formda her alanın kuralı görünür, istek '
      'gitmez', (tester) async {
    await openNew(tester);
    expect(find.byType(NotificationBell), findsNothing);
    expect(find.text('Seç'), findsNWidgets(2));
    await tap(tester, add);
    expect(find.text('Piyasa seç'), findsOneWidget);
    expect(find.text('Sektör seç'), findsOneWidget);
    expect(
      inField(
        'Sembol',
        'Sembol 1-20 karakter olmalı, sadece harf (A-Z) ve rakam içerebilir',
      ),
      findsOneWidget,
    );
    expect(inField('Ad', 'Varlık adı boş olamaz'), findsOneWidget);
    expect(
      inField('Başlangıç fiyatı (₺)', 'Başlangıç fiyatı yaz'),
      findsOneWidget,
    );
    expect(repository.created, isEmpty);

    // Seçince o alanın hatası kalkar, ötekiler durur.
    await choose(tester, 'Piyasa', 'Kripto para piyasası');
    expect(find.text('Piyasa seç'), findsNothing);
    expect(find.text('Sektör seç'), findsOneWidget);
  });

  testWidgets('FR-MKT-10 eklenen varlık backend\'in alanlarıyla gider, '
      'listeye dönülür ve liste yeniden okunur', (tester) async {
    await openNew(tester);
    await fill(tester);
    expect(textOf(tester, 'Sembol'), 'DENEME1');
    final before = repository.listRequests.length;
    await tap(tester, add);
    expect(repository.created.single.toJson(), {
      'marketId': markets[1].id,
      'sectorId': 7,
      'symbol': 'DENEME1',
      'name': 'Deneme varlığı',
      'initialPrice': 12.5,
    });
    expect(find.byType(MarketManagementScreen), findsOneWidget);
    expect(find.text('Varlık eklendi'), findsOneWidget);
    expect(repository.listRequests, hasLength(before + 1));
    expect(row(tester, 'DENEME1').name, 'Deneme varlığı');
  });

  testWidgets('FR-MKT-10 kayıtlı sembolün mesajı alanın altındadır, form '
      'dolu kalır', (tester) async {
    await openNew(tester);
    await fill(tester);
    repository.writeError = symbolTaken;
    await tap(tester, add);
    expect(inField('Sembol', symbolTaken.message), findsOneWidget);
    expect(find.byType(InfoBox), findsNothing);
    expect(textOf(tester, 'Ad'), '  Deneme varlığı ');
    expect(find.text('Kripto para piyasası'), findsOneWidget);

    repository.writeError = null;
    await tap(tester, add);
    expect(repository.created, hasLength(2));
    expect(find.byType(InstrumentFormScreen), findsNothing);
  });

  testWidgets('FR-MKT-10 backend\'in alan hataları ilgili alanın '
      'altındadır', (tester) async {
    await openNew(tester);
    await fill(tester);
    repository.writeError = const ApiException(
      status: 400,
      message: 'Piyasa kapalı, Fiyat hatalı',
      fieldErrors: {
        'marketId': 'Piyasa kapalı',
        'initialPrice': 'Fiyat hatalı',
      },
    );
    await tap(tester, add);
    expect(find.text('Piyasa kapalı'), findsOneWidget);
    expect(inField('Başlangıç fiyatı (₺)', 'Fiyat hatalı'), findsOneWidget);
    expect(find.byType(InfoBox), findsNothing);
  });

  testWidgets('NFR-MOB-01 alçak ekranda ekran ilk hatalı alana kayar', (
    tester,
  ) async {
    await openNew(tester, size: _lowScreen);
    final price = field('Başlangıç fiyatı (₺)');

    /// Form en alttayken gönderilir, "Piyasa" yukarıda görünmez.
    Future<void> submitFromBottom(String error) async {
      await tester.ensureVisible(price);
      await tester.pumpAndSettle();
      expect(isInView(tester, find.text('Piyasa')), isFalse, reason: error);
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(isInView(tester, find.text(error)), isTrue, reason: error);
    }

    // Formun kuralı: fiyatın hatası görünürdü, ilk hata yukarıdadır.
    await submitFromBottom('Piyasa seç');

    await fill(tester);
    repository.writeError = const ApiException(
      status: 400,
      message: 'Piyasa kapalı',
      fieldErrors: {'marketId': 'Piyasa kapalı'},
    );
    await submitFromBottom('Piyasa kapalı');
  });

  testWidgets('FR-MKT-10 cevap gelmezse mesaj kutudadır, istek yinelenmez, '
      'alanlar dolu kalır', (tester) async {
    await openNew(tester);
    await fill(tester);
    repository.writeError = _offline;
    await tap(tester, add);
    await tester.pump(const Duration(minutes: 1));
    expect(inBox(_noAnswer), findsOneWidget);
    expect(repository.created, hasLength(1));
    expect(textOf(tester, 'Sembol'), 'DENEME1');
  });

  testWidgets('FR-MKT-10 istek sürerken buton kilitlidir', (tester) async {
    await openNew(tester);
    await fill(tester);
    repository.writeGate = Completer();
    await tap(tester, add);
    expect(find.text('Varlık ekleniyor'), findsOneWidget);
    await tester.tap(find.text('Varlık ekleniyor'), warnIfMissed: false);
    await tester.pump();
    repository.writeGate!.complete();
    await tester.pumpAndSettle();
    expect(repository.created, hasLength(1));
  });

  testWidgets('NFR-MOB-02 piyasa veya sektör okunamazsa form yerine hata '
      'görünür', (tester) async {
    backend.markets.error = _offline;
    await openNew(tester);
    expect(find.byType(ErrorView), findsOneWidget);
    expect(add, findsNothing);
    backend.markets.error = null;
    await tap(tester, find.text('Tekrar dene'));
    await choose(tester, 'Piyasa', 'Borsa İstanbul');
    expect(add, findsOneWidget);
  });

  testWidgets('FR-MKT-11 düzenlemede sadece ad, sektör ve durum vardır, üçü '
      'birlikte gider', (tester) async {
    await openEdit(tester, 'AKBNK');
    expect(find.byType(InstrumentSummary), findsOneWidget);
    expect(field('Sembol'), findsNothing);
    expect(field('Başlangıç fiyatı (₺)'), findsNothing);
    expect(find.text('Bankacılık'), findsOneWidget);
    expect(find.text('Pasif varlığa emir verilemez.'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);

    await tester.enterText(field('Ad'), ' Akbank T.A.Ş. ');
    await choose(tester, 'Sektör', 'Teknoloji');
    await tap(tester, save);
    final (id, request) = repository.updates.single;
    expect(id, 2);
    expect(request.toJson(), {
      'name': 'Akbank T.A.Ş.',
      'sectorId': 7,
      'active': true,
    });
    expect(find.text('Varlık güncellendi'), findsOneWidget);
    expect(row(tester, 'AKBNK').name, 'Akbank T.A.Ş.');
  });

  testWidgets('FR-MKT-11 pasifleştirme onay ister, listede "Pasif" '
      'görünür', (tester) async {
    await openEdit(tester, 'AKBNK');
    await tap(tester, find.byType(Switch));
    await tap(tester, save);
    expect(inDialog('AKBNK pasifleştirilsin mi?'), findsOneWidget);
    expect(
      inDialog(
        'Bu varlığa emir verilemez. Sonra yeniden aktifleştirebilirsin.',
      ),
      findsOneWidget,
    );
    await tap(tester, inDialog('Vazgeç'));
    expect(repository.updates, isEmpty);

    await tap(tester, save);
    await tap(tester, inDialog('Pasifleştir'));
    expect(repository.updates.single.$2.active, isFalse);
    expect(row(tester, 'AKBNK').isPassive, isTrue);
  });

  testWidgets('FR-MKT-11 aktifleştirme ve pasif kalan varlığın adı onay '
      'istemez', (tester) async {
    await openEdit(tester, 'ESKI');
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    await tester.enterText(field('Ad'), 'Eski');
    await tap(tester, save);
    expect(find.byType(AlertDialog), findsNothing);
    expect(repository.updates.last.$2.active, isFalse);

    await openEdit(tester, 'ESKI');
    await tap(tester, find.byType(Switch));
    await tap(tester, save);
    expect(find.byType(AlertDialog), findsNothing);
    expect(repository.updates.last.$2.active, isTrue);
    expect(row(tester, 'ESKI').isPassive, isFalse);
  });

  testWidgets('FR-MKT-11 silinmiş varlığın mesajı kutudadır', (tester) async {
    await openEdit(tester, 'AKBNK');
    repository.instruments = [thyao];
    await tap(tester, save);
    expect(inBox('Varlık bulunamadı'), findsOneWidget);
    expect(find.byType(InstrumentFormScreen), findsOneWidget);
  });

  testWidgets('FR-MKT-11 düzenleme sayfası kayıtsız açılırsa listeye '
      'dönülür', (tester) async {
    await openList(tester);
    unawaited(container.read(routerProvider).push(Routes.editInstrument));
    await tester.pumpAndSettle();
    expect(find.byType(InstrumentFormScreen), findsNothing);
    expect(find.byType(MarketManagementScreen), findsOneWidget);
  });
}
