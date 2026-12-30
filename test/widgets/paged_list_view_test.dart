// P05 – Sayfalı liste görünümü testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/providers/paged_notifier.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/paged_list_view.dart';
import 'package:borsalig_mobile/widgets/refresh_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump_app.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');

void main() {
  var loadMoreCount = 0;
  var retryCount = 0;
  Completer<void>? refreshGate;

  setUp(() {
    loadMoreCount = 0;
    retryCount = 0;
    refreshGate = null;
  });

  PagedState<int> rows(
    int count, {
    int pages = 1,
    bool hasMore = false,
    ApiException? moreError,
  }) => PagedState(
    items: [for (var i = 0; i < count; i++) i],
    pages: pages,
    hasMore: hasMore,
    moreError: moreError,
  );

  Future<void> pumpList(
    WidgetTester tester,
    AsyncValue<PagedState<int>> value, {
    Size size = normalPhone,
  }) => pumpApp(
    tester,
    PagedListView<int>(
      value: value,
      itemBuilder: (context, item) =>
          SizedBox(height: 60, child: Text('Satır $item')),
      onLoadMore: () => loadMoreCount++,
      onRefresh: () => (refreshGate = Completer<void>()).future,
      onRetry: () => retryCount++,
      empty: const Text('Kayıt yok'),
      header: const SizedBox(height: 100, child: Text('Süzgeç')),
    ),
    size: size,
  );

  testWidgets('NFR-MOB-02 yükleme, hata ve boş durumda süzgeç yerindedir', (
    tester,
  ) async {
    for (final size in [normalPhone, landscapePhone]) {
      await pumpList(tester, const AsyncLoading(), size: size);
      expect(find.byType(LoadingView), findsOneWidget);
      expect(find.text('Süzgeç'), findsOneWidget);

      await pumpList(tester, AsyncError(_offline, .empty), size: size);
      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('Süzgeç'), findsOneWidget);
      await tester.ensureVisible(find.text('Tekrar dene'));
      await tester.pump();
      await tester.tap(find.text('Tekrar dene'));

      await pumpList(tester, AsyncData(rows(0)), size: size);
      expect(find.text('Kayıt yok'), findsOneWidget);
      expect(find.text('Süzgeç'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
    expect(retryCount, 2);
  });

  testWidgets('FR-MOB-14 listenin sonu görününce sonraki sayfa bir kez '
      'istenir', (tester) async {
    await pumpList(tester, AsyncData(rows(20, hasMore: true)));
    expect(loadMoreCount, 0);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(loadMoreCount, 1);
    // Fiyat yenilemesi aynı sayfayı ikinci kez istetmez.
    await pumpList(tester, AsyncData(rows(20, hasMore: true)));
    await tester.pumpAndSettle();
    expect(loadMoreCount, 1);

    // Yeni sayfa kısa kalır ve sonu hâlâ görünürse sıradaki de istenir.
    await pumpList(tester, AsyncData(rows(21, pages: 2, hasMore: true)));
    await tester.pumpAndSettle();
    expect(loadMoreCount, 2);
  });

  testWidgets('FR-MOB-14 sonraki sayfa hata alınca düğme beklenir', (
    tester,
  ) async {
    await pumpList(
      tester,
      AsyncData(rows(3, hasMore: true, moreError: _offline)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Satır 2'), findsOneWidget);
    expect(find.text('Sunucuya ulaşılamadı'), findsOneWidget);
    expect(loadMoreCount, 0);

    await tester.tap(find.text('Tekrar dene'));
    expect(loadMoreCount, 1);
  });

  testWidgets('FR-MOB-10 aşağı çekince şerit açılır, satırlar kalır', (
    tester,
  ) async {
    await pumpList(tester, AsyncData(rows(3)));
    await tester.fling(find.text('Satır 0'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Fiyatlar yenileniyor'), findsOneWidget);
    expect(tester.getSize(find.byType(RefreshBar)).height, 64);
    expect(find.text('Satır 0'), findsOneWidget);

    refreshGate!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(RefreshBar), findsNothing);
  });

  testWidgets('FR-MOB-10 yenileme hatasında satırlar kalır, ince şerit çıkar', (
    tester,
  ) async {
    final notifier = AsyncNotifierProvider<_FailingNotifier, PagedState<int>>(
      () => _FailingNotifier(rows(3)),
    );
    await pumpApp(
      tester,
      Consumer(
        builder: (context, ref, _) => PagedListView<int>(
          value: ref.watch(notifier),
          itemBuilder: (context, item) => Text('Satır $item'),
          onLoadMore: () {},
          onRefresh: ref.read(notifier.notifier).fail,
          onRetry: () {},
          empty: const Text('Kayıt yok'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(StaleBar), findsNothing);

    await tester.fling(find.text('Satır 0'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Fiyatlar güncellenemiyor'), findsOneWidget);
    expect(find.text('Satır 2'), findsOneWidget);
    expect(find.byType(ErrorView), findsNothing);
  });

  testWidgets('NFR-MOB-11 Flutter\'ın yuvarlak göstergesi hiç çizilmez', (
    tester,
  ) async {
    await pumpList(tester, AsyncData(rows(3, hasMore: true)));
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Satır 0')),
    );
    for (var i = 0; i < 5; i++) {
      await gesture.moveBy(const Offset(0, 60));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(RefreshProgressIndicator), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.byType(RefreshBar), findsOneWidget);
    refreshGate!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('NFR-MOB-01 süzgeç dikeyde sabittir, yatayda listeyle kayar', (
    tester,
  ) async {
    for (final (size, pinned) in [
      (normalPhone, true),
      (landscapePhone, false),
    ]) {
      await pumpList(tester, AsyncData(rows(40)), size: size);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(
        find.text('Süzgeç').hitTestable(),
        pinned ? findsOneWidget : findsNothing,
        reason: '$size',
      );
      // Aynı ekranda ikinci ölçüye geçmeden önce liste başa döner.
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 2000));
      await tester.pumpAndSettle();
      refreshGate?.complete();
      refreshGate = null;
      await tester.pumpAndSettle();
    }
  });
}

class _FailingNotifier extends AsyncNotifier<PagedState<int>> {
  _FailingNotifier(this._rows);

  final PagedState<int> _rows;

  @override
  Future<PagedState<int>> build() async => _rows;

  Future<void> fail() async => state = AsyncError(_offline, .empty);
}
