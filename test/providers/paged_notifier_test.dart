// P09B – Sayfalı liste testleri: satır silme ve sonraki sayfa
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/theme/app_theme.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/providers/paged_notifier.dart';
import 'package:borsalig_mobile/widgets/paged_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Backend'deki kayıtlar. Cevap istek anındaki hâlidir, [_gate] doluysa test
/// onu tamamlayana kadar bekler.
var _server = <int>[];
Completer<void>? _gate;
ApiException? _error;

class _Numbers extends PagedNotifier<int> {
  @override
  Future<PageResult<int>> fetchPage(int page, int size) async {
    final result = PageResult(
      content: _server.skip(page * size).take(size).toList(),
      page: page,
      totalPages: (_server.length / size).ceil(),
    );
    final error = _error;
    await _gate?.future;
    if (error != null) throw error;
    return result;
  }

  @override
  Object idOf(int item) => item;
}

final _numbersProvider =
    AsyncNotifierProvider.autoDispose<_Numbers, PagedState<int>>(_Numbers.new);

void main() {
  late ProviderContainer container;

  /// Listenin çizilen her hâlindeki satır sayısı.
  final sizes = <int>[];

  PagedState<int> now() => container.read(_numbersProvider).requireValue;

  Future<_Numbers> start(int count, {int pages = 1}) async {
    _server = [for (var id = 1; id <= count; id++) id];
    _gate = null;
    _error = null;
    sizes.clear();
    container = ProviderContainer.test(retry: (_, _) => null)
      ..listen(_numbersProvider, (_, next) {
        if (next.hasValue) sizes.add(next.requireValue.items.length);
      });
    await container.read(_numbersProvider.future);
    final numbers = container.read(_numbersProvider.notifier);
    for (var page = 1; page < pages; page++) {
      await numbers.loadMore();
    }
    return numbers;
  }

  /// Backend siler, ardından satır çıkarılır.
  Future<void> remove(_Numbers numbers, int id) {
    _server.remove(id);
    return numbers.removeItem(id);
  }

  Future<void> loadToEnd(_Numbers numbers) async {
    for (var i = 0; i < 20 && now().hasMore; i++) {
      await numbers.loadMore();
    }
    expect(now().hasMore, isFalse);
  }

  /// Bir sayfayı yola çıkarır, cevabını [_gate] tutar.
  (Future<void>, Completer<void>) startSlow(Future<void> Function() request) {
    final gate = _gate = Completer<void>();
    final slow = request();
    _gate = null;
    return (slow, gate);
  }

  test('FR-MOB-14 satır silinince sonraki sayfalarda kayıt '
      'atlanmaz', () async {
    for (final pages in [1, 2, 4]) {
      for (final removed in [1, 2, 19]) {
        final numbers = await start(105, pages: pages);
        for (var id = 1; id <= removed; id++) {
          await remove(numbers, id);
          expect(now().items, hasLength(pages * 20 - id));
        }
        await loadToEnd(numbers);
        expect(now().items, _server, reason: '$pages sayfa, $removed silme');
      }
    }
  });

  test('FR-MOB-14 son sayfa da yüklüyken silmek yeni istek açmaz', () async {
    final numbers = await start(25, pages: 2);
    await remove(numbers, 3);
    expect(now().items, _server);
    expect((now().pages, now().hasMore), (2, false));
  });

  test('FR-MOB-14 yoldaki sayfa ve yenileme silinen satırı geri getirmez, '
      'kayıt da atlatmaz', () async {
    for (final request in <Future<void> Function(_Numbers)>[
      (numbers) => numbers.loadMore(),
      (numbers) => numbers.reload(),
    ]) {
      final numbers = await start(60);
      final (slow, gate) = startSlow(() => request(numbers));
      await remove(numbers, 5);
      expect(now().isLoadingMore, isFalse, reason: 'alt satır takılı kalmaz');
      gate.complete();
      await slow;
      expect(now().items, isNot(contains(5)));
      await loadToEnd(numbers);
      expect(now().items.toSet(), _server.toSet());
    }
  });

  test('FR-MOB-14 yüklü satırların hepsi silinince sonrakiler gelir, liste boş '
      'görünmez', () async {
    final numbers = await start(30);
    for (var id = 1; id <= 20; id++) {
      await remove(numbers, id);
    }
    expect(now().items, _server);
    expect(now().hasMore, isFalse);
    expect(sizes, isNot(contains(0)));

    for (final id in [..._server]) {
      await remove(numbers, id);
    }
    expect(now().items, isEmpty, reason: 'gerçekten bitince boştur');
  });

  test('FR-MOB-14 sonraki sayfa boş gelirse liste biter, hata '
      'görünmez', () async {
    final numbers = await start(21);
    // Son sayfanın tek kaydı başka cihazda silinir.
    _server.remove(21);
    await numbers.loadMore();
    expect(now().items, _server);
    expect((now().hasMore, now().moreError), (false, null));
  });

  test('FR-MOB-14 sonraki sayfanın hatası silmeden sonra da '
      'durur', () async {
    final numbers = await start(45);
    _error = const ApiException(message: 'Sunucuya ulaşılamadı');
    await numbers.loadMore();
    await remove(numbers, 1);
    expect(now().moreError, _error, reason: 'kendiliğinden istek atılmaz');
    _error = null;
    await loadToEnd(numbers);
    expect(now().items, _server);
  });

  /// 45 kayıtlık listeyi ekranda açar. İlk sayfa hemen gelir; sonuna
  /// kaydırınca istenen sayfanın cevabını [gate], hatasını [error] belirler.
  Future<_Numbers> showEnd(
    WidgetTester tester, {
    Completer<void>? gate,
    ApiException? error,
  }) async {
    _server = [for (var id = 1; id <= 45; id++) id];
    _gate = null;
    _error = null;
    container = ProviderContainer.test(retry: (_, _) => null);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) {
                final numbers = ref.watch(_numbersProvider.notifier);
                return PagedListView(
                  value: ref.watch(_numbersProvider),
                  itemBuilder: (context, item) =>
                      SizedBox(height: 100, child: Text('$item')),
                  onLoadMore: numbers.loadMore,
                  onRefresh: numbers.reload,
                  onRetry: () {},
                  empty: const Text('boş'),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    _gate = gate;
    _error = error;
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -5000));
    await tester.pump();
    await tester.pump();
    expect(now().items, hasLength(20));
    return container.read(_numbersProvider.notifier);
  }

  /// Listenin sonu "Yükleniyor"da takılmamış, kalan kayıtlar gelmiştir.
  Future<void> expectReachesEnd(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }
    expect(now().items.length, greaterThan(20));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -9000));
    await tester.pumpAndSettle();
    expect(now().items.toSet(), _server.toSet());
  }

  testWidgets('FR-MOB-14 sonraki sayfa beklenirken art arda silince o sayfa '
      'yine gelir', (tester) async {
    final gate = Completer<void>();
    final numbers = await showEnd(tester, gate: gate);
    for (final id in [20, 19, 18]) {
      await remove(numbers, id);
      await tester.pump();
      await tester.pump();
    }
    _gate = null;
    gate.complete();
    await expectReachesEnd(tester);
  });

  testWidgets('FR-MOB-14 sonraki sayfa beklenirken liste yeniden okununca o '
      'sayfa yine gelir', (tester) async {
    final gate = Completer<void>();
    final numbers = await showEnd(tester, gate: gate);
    // Eski sayfanın kayıtları yeni listeye karışırsa belli olsun.
    _server = [for (var id = 101; id <= 145; id++) id];
    _gate = null;
    await numbers.reload();
    await tester.pump();
    gate.complete();
    await expectReachesEnd(tester);
  });

  testWidgets('FR-MOB-14 sonraki sayfa hata almışken liste yeniden okununca o '
      'sayfa yine istenir', (tester) async {
    final numbers = await showEnd(
      tester,
      error: const ApiException(message: 'Sunucuya ulaşılamadı'),
    );
    expect(find.text('Tekrar dene'), findsOneWidget);
    _error = null;
    await numbers.reload();
    await expectReachesEnd(tester);
  });
}
