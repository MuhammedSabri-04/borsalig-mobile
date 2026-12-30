// P03 – Ortak widget'ların ölçü ve kontrast testleri, P04 – sahte yetki
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/providers/permission_providers.dart';
import 'package:borsalig_mobile/widgets/empty_state.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:borsalig_mobile/widgets/permission_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_settings_storage.dart';
import '../support/pump_app.dart';

void main() {
  final views = <String, Widget>{
    'LoadingView': const LoadingView(),
    'LoadingView iskelet': const LoadingView(skeleton: 5),
    'ErrorView': ErrorView(
      error: const ApiException(message: 'Sunucuya ulaşılamadı'),
      onRetry: () {},
    ),
    'EmptyState': EmptyState(
      title: 'Henüz bir ligde değilsin',
      message: 'Kendi ligini kur veya davet koduyla bir lige katıl.',
      actions: [
        FilledButton(onPressed: () {}, child: const Text('Lig oluştur')),
        OutlinedButton(onPressed: () {}, child: const Text('Kodla katıl')),
      ],
    ),
    'PermissionGate': Center(
      child: PermissionGate(
        permission: Permissions.orderCreate,
        child: FilledButton(onPressed: () {}, child: const Text('Al')),
      ),
    ),
  };
  final settings = FakeSettingsStorage(developerMode: true);
  final overrides = [permissionsProvider.overrideWithValue(const {})];

  for (final MapEntry(key: name, value: view) in views.entries) {
    testWidgets('NFR-MOB-01 $name küçük, büyük yazılı ve yatay ekrana sığar', (
      tester,
    ) async {
      for (final (size, scale) in [
        (smallPhone, 1.0),
        (smallPhone, 1.3),
        (landscapePhone, 1.3),
      ]) {
        await pumpApp(
          tester,
          view,
          size: size,
          textScale: scale,
          settings: settings,
          overrides: overrides,
        );
        expect(tester.takeException(), isNull, reason: '$size x$scale');
      }
    });

    for (final dark in [false, true]) {
      final theme = dark ? 'koyu' : 'açık';
      testWidgets('NFR-MOB-11 $name $theme temada okunur ve dokunulur', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await pumpApp(
          tester,
          view,
          dark: dark,
          settings: settings,
          overrides: overrides,
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        semantics.dispose();
      });
    }
  }
}
