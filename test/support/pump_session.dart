// P04 – Testlerde uygulamayı oturumuyla açma yardımcısı, P05 – overrides,
// P09 – bildirimler, P10 – boş backend
import 'package:borsalig_mobile/app.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/providers/notification_providers.dart';
import 'package:borsalig_mobile/services/api_client.dart';
import 'package:dio/dio.dart' show HttpClientAdapter;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'empty_api.dart';
import 'fake_auth_repository.dart';
import 'fake_notification_repository.dart';
import 'fake_settings_storage.dart';
import 'pump_app.dart';

/// Bütün uygulamayı (router, menü, mesajlar) sahte [repository] ile açar.
/// [savedToken] verilirse cihazda önceki oturumun token'ı varmış gibi başlar,
/// [routes] verilirse uygulamanın sayfaları yerine onlar kullanılır.
/// Diğer sahte repository'ler [overrides] ile verilir. Verilmeyenlerin isteği
/// [api]'ye gider: girişli her test önce ana sayfayı açar, varsayılan
/// [emptyApi] onun bölümlerini boş gösterir.
Future<ProviderContainer> pumpSession(
  WidgetTester tester,
  FakeAuthRepository repository, {
  String? savedToken,
  List<RouteBase>? routes,
  FakeSettingsStorage? settings,
  FakeNotificationRepository? notifications,
  HttpClientAdapter? api,
  Size size = normalPhone,
  double textScale = 1,
  bool animations = false,
  List<Override> overrides = const [],
}) async {
  FlutterSecureStorage.setMockInitialValues({'auth_token': ?savedToken});
  setDevice(tester, size: size, textScale: textScale, animations: animations);
  await tester.pumpWidget(
    ProviderScope(
      // Aynı testte uygulama ikinci kez açılırsa baştan başlar.
      key: UniqueKey(),
      retry: (_, _) => null,
      overrides: [
        settingsStorageProvider.overrideWithValue(
          settings ?? FakeSettingsStorage(),
        ),
        authRepositoryProvider.overrideWithValue(repository),
        apiClientProvider.overrideWith(
          (ref) => ApiClient(
            baseUrl: 'https://example.com/api/v1',
            tokenStorage: ref.watch(tokenStorageProvider),
            httpAdapter: api ?? emptyApi(),
          ),
        ),
        if (routes != null)
          routerProvider.overrideWith(
            (ref) => createRouter(ref, routes: routes),
          ),
        // Girişli her ekranda zil vardır, sayıyı ister.
        notificationRepositoryProvider.overrideWithValue(
          notifications ?? FakeNotificationRepository(),
        ),
        ...overrides,
      ],
      child: const BorsaLigApp(),
    ),
  );
  // Token'ın okunması ve ilk cevap. `pumpAndSettle` açılışta kullanılmaz,
  // bekleyen istek varken animasyon açıksa bitmez.
  for (var i = 0; i < 3; i++) {
    await tester.pump();
  }
  if (!animations) await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(BorsaLigApp)));
}

/// Backend'in 403'ü gelmiş gibi yetkileri yeniletir.
Future<void> refreshPermissions(
  WidgetTester tester,
  ProviderContainer container,
) async {
  await container.read(authProvider.notifier).refreshUser();
  await tester.pumpAndSettle();
}
