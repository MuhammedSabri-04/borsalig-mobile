// P09 – Bildirim provider testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/providers/notification_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_notification_repository.dart';

const _offline = ApiException(message: 'Sunucuya ulaşılamadı');

void main() {
  late FakeNotificationRepository repository;
  late ProviderContainer container;

  /// [body] bitince provider'lar kapatılır, yoksa Timer'lar açık kalırdı.
  void providerTest(
    String name,
    Future<void> Function(WidgetTester tester) body,
  ) => testWidgets(name, (tester) async {
    repository = FakeNotificationRepository(
      notifications: [
        for (var id = 25; id > 0; id--) notification(id, isRead: id <= 22),
      ],
    );
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [notificationRepositoryProvider.overrideWithValue(repository)],
    );
    try {
      await body(tester);
    } finally {
      container.dispose();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    }
  });

  AsyncValue<int> count() => container.read(unreadCountProvider);
  NotificationActions actions() => container.read(notificationActionsProvider);
  List<int> unreadIds() => [
    for (final item in container.read(notificationsProvider).requireValue.items)
      if (!item.isRead) item.id,
  ];

  void setLifecycle(WidgetTester tester, List<AppLifecycleState> states) =>
      states.forEach(tester.binding.handleAppLifecycleStateChanged);

  providerTest('FR-MOB-11 sayı 30 saniyede bir istenir', (tester) async {
    container.listen(unreadCountProvider, (_, _) {});
    await tester.pump();
    expect((count().value, repository.countRequests), (3, 1));

    repository.unreadCount = 5;
    await tester.pump(const Duration(seconds: 29));
    expect(repository.countRequests, 1);
    await tester.pump(const Duration(seconds: 1));
    expect((count().value, repository.countRequests), (5, 2));
  });

  providerTest('FR-MOB-11 arkadayken istek yok, öne gelince hemen bir '
      'istek', (tester) async {
    container.listen(unreadCountProvider, (_, _) {});
    await tester.pump();
    setLifecycle(tester, [.inactive, .hidden, .paused]);
    await tester.pump(const Duration(minutes: 5));
    expect(repository.countRequests, 1);

    repository.unreadCount = 4;
    setLifecycle(tester, [.hidden, .inactive, .resumed]);
    await tester.pump();
    expect((count().value, repository.countRequests), (4, 2));
  });

  providerTest('FR-MOB-11 ilk okuma hata alırsa sayı 0 olur, 30 saniye sonra '
      'gelir', (tester) async {
    repository.countError = _offline;
    container.listen(unreadCountProvider, (_, _) {});
    await tester.pump();
    expect((count().value, count().hasError), (0, false));

    repository.countError = null;
    await tester.pump(const Duration(seconds: 30));
    expect(count().value, 3);
  });

  providerTest('FR-MOB-11 sonraki okuma hata alırsa son sayı kalır', (
    tester,
  ) async {
    container.listen(unreadCountProvider, (_, _) {});
    await tester.pump();
    repository.countError = _offline;
    await tester.pump(const Duration(seconds: 30));
    expect((count().value, repository.countRequests), (3, 2));

    repository
      ..countError = null
      ..unreadCount = 6;
    await tester.pump(const Duration(seconds: 30));
    expect((count().value, count().hasError), (6, false));
  });

  providerTest('FR-NTF-02 satır yerinde değişir, sayı yeniden okunur', (
    tester,
  ) async {
    container
      ..listen(unreadCountProvider, (_, _) {})
      ..listen(notificationsProvider, (_, _) {});
    await tester.pump();
    await container.read(notificationsProvider.notifier).loadMore();
    expect(unreadIds(), [25, 24, 23]);

    await actions().markRead(notification(24));
    expect(unreadIds(), [25, 23]);
    expect(count().value, 2);
    expect(
      container.read(notificationsProvider).requireValue.items,
      hasLength(25),
      reason: 'yüklü ikinci sayfa kalır',
    );
    expect(repository.listRequests, hasLength(2), reason: 'liste okunmaz');
    expect(repository.countRequests, 2);
  });

  providerTest('FR-NTF-02 aynı bildirim için tek istek, okunmuşta istek '
      'yok', (tester) async {
    container.listen(unreadCountProvider, (_, _) {});
    await tester.pump();
    final gate = repository.gate = Completer<void>();
    final item = notification(24);
    unawaited(actions().markRead(item));
    unawaited(actions().markRead(item));
    unawaited(actions().markRead(notification(1, isRead: true)));
    expect(repository.readIds, [24]);
    gate.complete();
    await tester.pump();

    // Hata aldıysa yeniden denenebilir.
    repository
      ..gate = null
      ..writeError = _offline;
    await actions().markRead(notification(23));
    repository.writeError = null;
    await actions().markRead(notification(23));
    expect(repository.readIds, [24, 23, 23]);
  });

  providerTest('FR-NTF-02 okundu yapma hatası yutulur, satır okunmamış '
      'kalır', (tester) async {
    container
      ..listen(unreadCountProvider, (_, _) {})
      ..listen(notificationsProvider, (_, _) {});
    await tester.pump();
    repository.writeError = _offline;
    await actions().markRead(notification(24));
    expect(unreadIds(), [25, 24, 23]);
    expect(count().value, 3);
  });

  providerTest('FR-NTF-02 sayfa kapanmışsa liste ve sayı boşuna '
      'okunmaz', (tester) async {
    await actions().markRead(notification(24));
    await actions().markAllRead();
    await tester.pump();
    expect(repository.readIds, [24]);
    expect(repository.readAllCount, 1);
    expect(repository.listRequests, isEmpty);
    expect(repository.countRequests, 0);
  });

  providerTest('FR-NTF-02 süren okumanın eski sayısı rozette kalmaz', (
    tester,
  ) async {
    container.listen(unreadCountProvider, (_, _) {});
    await tester.pump();
    // Periyodik okuma yola çıkar, cevabı okundu isteğinden sonra gelir.
    final gate = repository.gate = Completer<void>();
    await tester.pump(const Duration(seconds: 30));
    repository.gate = null;
    unawaited(actions().markRead(notification(24)));
    await tester.pump();
    gate.complete();
    await tester.pump();
    expect((count().value, repository.countRequests), (2, 3));
  });

  providerTest('FR-NTF-03 tümü okununca liste ve sayı yeniden okunur', (
    tester,
  ) async {
    container
      ..listen(unreadCountProvider, (_, _) {})
      ..listen(notificationsProvider, (_, _) {});
    await tester.pump();
    await actions().markAllRead();
    expect(unreadIds(), isEmpty);
    expect(count().value, 0);
    expect((repository.readAllCount, repository.countRequests), (1, 2));
    expect(repository.listRequests, hasLength(2));
  });

  providerTest('FR-NTF-03 hata fırlatılır, liste değişmez', (tester) async {
    container
      ..listen(unreadCountProvider, (_, _) {})
      ..listen(notificationsProvider, (_, _) {});
    await tester.pump();
    repository.writeError = _offline;
    await expectLater(actions().markAllRead(), throwsA(same(_offline)));
    await tester.pump();
    expect(unreadIds(), [25, 24, 23]);
    expect(repository.listRequests, hasLength(1));
    expect((count().value, repository.countRequests), (3, 2));
  });
}
