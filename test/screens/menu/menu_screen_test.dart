// P15 – Dört rolün menüsü, 06 bölüm 6'daki tabloyla
import 'dart:io';

import 'package:borsalig_mobile/screens/menu/menu_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/pump_session.dart';
import '../../support/test_users.dart';

const _header = '| Rol | Alt menü | Menü → İşlemler | Menü → Yönetim |';

/// 06'daki "dört rolün görünümü" tablosundan [role] satırının üç hücresi.
/// Beklenen değer dokümandan okunur: menü değişince 06 da güncellenmelidir.
List<List<String>> _documented(String role) {
  final lines = File('docs/06-authentication-authorization.md')
      .readAsLinesSync();
  final row = lines
      .skip(lines.indexOf(_header) + 2)
      .takeWhile((line) => line.startsWith('|'))
      .map((line) => [for (final cell in line.split('|')) cell.trim()])
      .singleWhere((cells) => cells[1] == role);
  return [
    for (final cell in row.sublist(2, 5))
      if (cell == 'Yok') <String>[] else cell.split(', '),
  ];
}

/// Menü sayfasındaki bütün yazılar, yukarıdan aşağı. Fazladan bir öğe de
/// testi bozar.
List<String?> _textsFromTop(WidgetTester tester) {
  final texts = find.descendant(
    of: find.byType(MenuScreen),
    matching: find.byType(Text),
  );
  final found = [
    for (final element in texts.evaluate())
      (
        text: (element.widget as Text).data,
        top: tester.getTopLeft(find.byWidget(element.widget)).dy,
      ),
  ]..sort((a, b) => a.top.compareTo(b.top));
  return [for (final item in found) item.text];
}

void main() {
  for (final user in [investor, viewer, marketManager, admin]) {
    testWidgets('FR-MOB-09 ${user.roleLabel} sadece kendi menüsünü görür', (
      tester,
    ) async {
      final [tabs, operations, management] = _documented(user.roleLabel);
      await pumpSession(
        tester,
        FakeAuthRepository(user: user),
        savedToken: 'token-1',
        overrides: FakeBackend().overrides,
      );
      expect([
        for (final tab in tester.widgetList<NavigationDestination>(
          find.byType(NavigationDestination),
        ))
          tab.label,
      ], tabs);

      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      expect(_textsFromTop(tester), [
        'Menü',
        '${user.displayName} · ${user.roleLabel}',
        if (operations.isNotEmpty) ...['İşlemler', ...operations],
        if (management.isNotEmpty) ...['Yönetim', ...management],
        'Hesap',
        'Profil',
        'Ayarlar',
      ]);
    });
  }
}
