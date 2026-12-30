// P03 – Hata ve boş durum testleri
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/widgets/empty_state.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump_app.dart';

void main() {
  final cases = <String, (Object, List<String>)>{
    'cevap yoksa bağlantı açıklaması': (
      const ApiException(message: 'Sunucuya ulaşılamadı'),
      [
        'Sunucuya ulaşılamadı',
        'İnternet bağlantını kontrol et. '
            'Sunucu uyuyorsa açılması 1–2 dakika sürebilir.',
      ],
    ),
    '404 için kayıt bulunamadı': (
      const ApiException(status: 404, message: 'Lig bulunamadı: 7'),
      ['Kayıt bulunamadı', 'Lig bulunamadı: 7'],
    ),
    '5xx için sunucu hatası': (
      const ApiException(status: 503, message: 'ayrıntı'),
      ['Sunucuda bir hata oluştu', 'Biraz sonra yeniden dene.'],
    ),
    'diğerlerinde backend mesajı': (
      const ApiException(status: 422, message: 'Bu lig henüz başlamadı'),
      ['Bu lig henüz başlamadı'],
    ),
    'beklenmeyen hatada genel mesaj': (
      StateError('iç ayrıntı'),
      ['Beklenmeyen bir hata oluştu'],
    ),
  };

  for (final MapEntry(key: name, value: (error, texts)) in cases.entries) {
    testWidgets('NFR-MOB-02 $name yazar', (tester) async {
      await pumpApp(tester, ErrorView(error: error, onRetry: () {}));
      final shown = tester
          .widgetList<Text>(find.byType(Text))
          .map((text) => text.data)
          .toList();
      expect(shown, [...texts, 'Tekrar dene']);
    });
  }

  testWidgets('NFR-MOB-02 Tekrar dene yeniden istek başlatır', (tester) async {
    var retries = 0;
    await pumpApp(
      tester,
      ErrorView(error: StateError('x'), onRetry: () => retries++),
    );
    await tester.tap(find.text('Tekrar dene'));
    expect(retries, 1);
  });

  testWidgets('NFR-MOB-02 boş listede açıklama ve buton görünür', (
    tester,
  ) async {
    var taps = 0;
    await pumpApp(
      tester,
      EmptyState(
        title: 'Henüz listen yok',
        message: 'Takip etmek istediğin varlıkları bir listede topla.',
        actions: [
          FilledButton(
            onPressed: () => taps++,
            child: const Text('Liste oluştur'),
          ),
        ],
      ),
    );
    expect(find.text('Henüz listen yok'), findsOneWidget);
    await tester.tap(find.text('Liste oluştur'));
    expect(taps, 1);
  });
}
