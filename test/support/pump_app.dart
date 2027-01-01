// P03 – Testlerde widget açma yardımcısı, P09 – bildirimler,
// P15 – tablet ölçüsü
import 'package:borsalig_mobile/core/theme/app_theme.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/providers/notification_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'fake_notification_repository.dart';
import 'fake_settings_storage.dart';

const smallPhone = Size(360, 640);
const normalPhone = Size(390, 844);
const landscapePhone = Size(844, 390);
const tablet = Size(800, 1280);

/// Ekran ölçüsünü ve cihaz ayarlarını test bitince geri alarak değiştirir.
/// Gösterge sürekli hareketli olduğu için animasyonlar varsayılan kapalıdır,
/// açıkken `pumpAndSettle` hiç bitmez.
void setDevice(
  WidgetTester tester, {
  Size size = normalPhone,
  double textScale = 1,
  bool animations = false,
}) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final dispatcher = tester.platformDispatcher
    ..textScaleFactorTestValue = textScale
    ..accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
      disableAnimations: !animations,
    );
  addTearDown(dispatcher.clearAllTestValues);
}

/// [child]'ı uygulamanın temasıyla ve Türkçe olarak açar.
Future<void> pumpApp(
  WidgetTester tester,
  Widget child, {
  Size size = normalPhone,
  double textScale = 1,
  bool animations = false,
  bool dark = false,
  FakeSettingsStorage? settings,
  FakeNotificationRepository? notifications,
  List<Override> overrides = const [],
}) {
  setDevice(tester, size: size, textScale: textScale, animations: animations);
  return tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        settingsStorageProvider.overrideWithValue(
          settings ?? FakeSettingsStorage(),
        ),
        // Girişli her ekranda zil vardır, sayıyı ister.
        notificationRepositoryProvider.overrideWithValue(
          notifications ?? FakeNotificationRepository(),
        ),
        ...overrides,
      ],
      child: MaterialApp(
        theme: dark ? AppTheme.dark : AppTheme.light,
        locale: const Locale('tr'),
        supportedLocales: const [Locale('tr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(body: child),
      ),
    ),
  );
}
