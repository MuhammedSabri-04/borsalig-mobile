// P03 – Testlerin ortak hazırlığı
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// `flutter test` bu dosyayı kendisi bulur ve her test dosyasından önce
/// çalıştırır. Uygulamanın yazı tipleri yüklenir; yoksa testler bütün harfleri
/// aynı genişlikte kare çizer ve taşma ölçümü gerçeği göstermez.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final family in ['SofiaSans', 'SofiaSansExtraCondensed']) {
    final bytes = await File('assets/fonts/$family.ttf').readAsBytes();
    final loader = FontLoader(family)
      ..addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
  }
  await testMain();
}
