// P08 – Fiyat alarmları ekranı testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/screens/alerts/alert_row.dart';
import 'package:borsalig_mobile/screens/alerts/alerts_screen.dart';
import 'package:borsalig_mobile/screens/markets/instrument_detail_screen.dart';
import 'package:borsalig_mobile/screens/markets/markets_screen.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/refresh_bar.dart';
import 'package:borsalig_mobile/widgets/status_badge.dart';
import 'package:borsalig_mobile/widgets/symbol_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_alert_repository.dart';
import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/pump_app.dart';
import '../../support/pump_session.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');

void main() {
  late FakeBackend backend;
  late FakeAlertRepository repository;

  setUp(() {
    backend = FakeBackend();
    repository = backend.alerts
      ..alerts = [
        alert(3, condition: 'BELOW', targetPrice: 94000.1234),
        alert(
          2,
          instrumentId: 1,
          symbol: 'THYAO',
          targetPrice: 320,
          triggeredAt: DateTime(2026, 12, 24, 14, 12),
        ),
      ];
  });

  Future<void> open(
    WidgetTester tester, {
    Size size = normalPhone,
    bool settle = true,
  }) async {
    final container = await pumpSession(
      tester,
      FakeAuthRepository(),
      savedToken: 'token-1',
      size: size,
      overrides: backend.overrides,
    );
    unawaited(container.read(routerProvider).push(Routes.alerts));
    settle ? await tester.pumpAndSettle() : await tester.pump();
    await tester.pump();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder row(int id) => find.byKey(ValueKey(id));
  Finder inRow(int id, String text) =>
      find.descendant(of: row(id), matching: find.text(text));

  Future<void> chooseDelete(WidgetTester tester, String symbol) async {
    await tap(tester, find.byTooltip('$symbol alarmı seçenekleri'));
    await tap(tester, find.text('Sil'));
  }

  testWidgets('FR-ALR-06 satırda koşul, hedef, durum ve kurulma zamanı '
      'vardır', (tester) async {
    await open(tester);
    expect(
      find.descendant(
        of: row(3),
        matching: find.text('BTC  Fiyat altına inince', findRichText: true),
      ),
      findsOneWidget,
    );
    expect(inRow(3, '94.000,1234 ₺'), findsOneWidget);
    expect(inRow(3, 'Kuruldu 24.12.2026 13:48'), findsOneWidget);
    final badge = tester.widget<StatusBadge>(
      find.descendant(of: row(3), matching: find.byType(StatusBadge)),
    );
    expect((badge.label, badge.tone), ('Aktif', BadgeTone.green));
    // Sıra backend'indir.
    expect(
      [
        for (final item in tester.widgetList<AlertRow>(find.byType(AlertRow)))
          item.alert.id,
      ],
      [3, 2],
    );

    await tap(tester, inRow(3, '94.000,1234 ₺'));
    expect(
      tester
          .widget<InstrumentDetailScreen>(find.byType(InstrumentDetailScreen))
          .id,
      11,
    );
  });

  testWidgets('FR-ALR-03 tetiklenen alarm soluktur, zamanı yazar', (
    tester,
  ) async {
    await open(tester);
    expect(inRow(2, 'Tetiklendi 24.12.2026 14:12'), findsOneWidget);
    final badge = tester.widget<StatusBadge>(
      find.descendant(of: row(2), matching: find.byType(StatusBadge)),
    );
    expect((badge.label, badge.tone), ('Tetiklendi', BadgeTone.gray));

    final scheme = Theme.of(tester.element(row(2))).colorScheme;
    Color? colorOf(int id) => tester
        .widget<SymbolLine>(
          find.descendant(of: row(id), matching: find.byType(SymbolLine)),
        )
        .color;
    expect(colorOf(2), scheme.onSurfaceVariant);
    expect(colorOf(3), scheme.onSurface);
  });

  testWidgets('FR-ALR-04 menüde sadece "Sil" vardır, düzenleme yoktur', (
    tester,
  ) async {
    await open(tester);
    for (final symbol in ['BTC', 'THYAO']) {
      await tap(tester, find.byTooltip('$symbol alarmı seçenekleri'));
      final options = find.descendant(
        of: find.byWidgetPredicate((widget) => widget is PopupMenuItem),
        matching: find.byType(Text),
      );
      expect(
        [for (final text in tester.widgetList<Text>(options)) text.data],
        ['Sil'],
      );
      await tester.tapAt(const Offset(10, 700));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('FR-ALR-07 vazgeçince istek yok, onaylayınca silinir', (
    tester,
  ) async {
    await open(tester);
    await chooseDelete(tester, 'BTC');
    expect(find.text('Alarm silinsin mi?'), findsOneWidget);
    expect(find.text('BTC alarmı silinir.'), findsOneWidget);
    await tap(tester, find.text('Vazgeç'));
    expect(repository.deleted, isEmpty);

    await chooseDelete(tester, 'BTC');
    await tap(tester, find.text('Alarmı sil'));
    expect(repository.deleted, [3]);
    expect(find.text('Alarm silindi'), findsOneWidget);
    expect(row(3), findsNothing);
    expect(row(2), findsOneWidget);
  });

  testWidgets('FR-ALR-07 tetiklenmiş alarm da silinir', (tester) async {
    await open(tester);
    await chooseDelete(tester, 'THYAO');
    await tap(tester, find.text('Alarmı sil'));
    expect(repository.deleted, [2]);
    expect(row(2), findsNothing);
  });

  testWidgets('FR-ALR-07 onay beklerken tetiklenen alarm silinir', (
    tester,
  ) async {
    await open(tester);
    await chooseDelete(tester, 'BTC');
    repository.alerts = [
      alert(3, triggeredAt: DateTime(2026, 12, 24, 14, 20)),
      repository.alerts.last,
    ];
    await tap(tester, find.text('Alarmı sil'));
    expect(find.text('Alarm silindi'), findsOneWidget);
    expect(row(3), findsNothing);
  });

  testWidgets('FR-ALR-07 silinirken menü kilitlidir, hatada satır kalır', (
    tester,
  ) async {
    await open(tester);
    await chooseDelete(tester, 'BTC');
    repository.writeError = _offline;
    final gate = repository.gate = Completer<void>();
    await tap(tester, find.text('Alarmı sil'));
    await tap(tester, find.byTooltip('BTC alarmı seçenekleri'));
    expect(find.text('Sil'), findsNothing);
    gate.complete();
    await tester.pumpAndSettle();
    expect(
      find.text('Sunucudan cevap gelmedi. İşlem yapılmış olabilir.'),
      findsOneWidget,
    );
    expect(repository.deleted, [3]);
    expect(repository.listRequests, hasLength(2));
    expect(row(3), findsOneWidget);
  });

  testWidgets('FR-ALR-07 bu arada silinmiş alarmda mesaj görünür, satır '
      'kalkar', (tester) async {
    await open(tester);
    repository.alerts = [repository.alerts.last];
    await chooseDelete(tester, 'BTC');
    await tap(tester, find.text('Alarmı sil'));
    expect(find.text('Alarm bulunamadı'), findsOneWidget);
    expect(row(3), findsNothing);
  });

  testWidgets('FR-MOB-14 alarmlar sayfa sayfa gelir', (tester) async {
    repository.alerts = [for (var i = 45; i > 0; i--) alert(i)];
    await open(tester);
    expect(repository.listRequests, [(page: 0, size: 20)]);
    await tester.scrollUntilVisible(
      row(1),
      400,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 100,
    );
    expect(
      [for (final request in repository.listRequests) request.page],
      [0, 1, 2],
    );
  });

  testWidgets('FR-ALR-06 aşağı çekince yeniden okunur, kendiliğinden '
      'okunmaz', (tester) async {
    await open(tester);
    await tester.pump(const Duration(minutes: 5));
    expect(repository.listRequests, hasLength(1));

    final gate = repository.gate = Completer<void>();
    await tester.fling(row(3), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Alarmlar yenileniyor'), findsOneWidget);
    expect(row(3), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(RefreshBar), findsNothing);
    expect(repository.listRequests, hasLength(2));
  });

  testWidgets('FR-ALR-06 "Yeni alarm" Piyasalar\'a gider', (tester) async {
    for (final size in [normalPhone, landscapePhone]) {
      await open(tester, size: size);
      await tap(tester, find.text('Yeni alarm'));
      expect(find.byType(MarketsScreen), findsOneWidget);
      expect(find.byType(AlertsScreen), findsNothing);
    }
  });

  testWidgets('NFR-MOB-02 yükleniyor, hata, "Tekrar dene" ve boş durum', (
    tester,
  ) async {
    final gate = repository.gate = Completer<void>();
    repository
      ..error = _offline
      ..alerts = [];
    await open(tester, settle: false);
    expect(find.byType(LoadingView), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(ErrorView), findsOneWidget);

    repository.error = null;
    await tap(tester, find.text('Tekrar dene'));
    expect(find.text('Henüz alarmın yok'), findsOneWidget);
    expect(find.text('Varlık detayından alarm kurabilirsin'), findsOneWidget);
    expect(find.text('Yeni alarm'), findsOneWidget);
  });
}
