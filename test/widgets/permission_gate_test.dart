// P03 – PermissionGate testleri
import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/providers/permission_providers.dart';
import 'package:borsalig_mobile/widgets/permission_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_settings_storage.dart';
import '../support/pump_app.dart';

void main() {
  Future<void> pumpGate(
    WidgetTester tester, {
    Set<String> owned = const {},
    bool developerMode = false,
  }) => pumpApp(
    tester,
    const Center(
      child: PermissionGate(
        permission: Permissions.orderCreate,
        child: Text('Al'),
      ),
    ),
    settings: FakeSettingsStorage(developerMode: developerMode),
    overrides: [permissionsProvider.overrideWithValue(owned)],
  );

  testWidgets('FR-MOB-13 yetkisi olan öğeyi işaretsiz görür', (tester) async {
    await pumpGate(
      tester,
      owned: {Permissions.orderCreate},
      developerMode: true,
    );
    expect(find.text('Al'), findsOneWidget);
    expect(find.text('geliştirici'), findsNothing);
  });

  testWidgets('FR-MOB-13 yetkisi olmayan öğeyi görmez', (tester) async {
    await pumpGate(tester, owned: {Permissions.leagueRead});
    expect(find.text('Al'), findsNothing);
  });

  testWidgets('FR-MOB-13 geliştirici modunda gizli öğe işaretli görünür', (
    tester,
  ) async {
    await pumpGate(tester, developerMode: true);
    expect(find.text('Al'), findsOneWidget);
    expect(find.text('geliştirici'), findsOneWidget);
  });
}
